# frozen_string_literal: true

require "yaml"

module CatalogSite
  class Application
    Chart = Data.define(:name, :url, :version, :type) do
      def oci? = type == :oci

      # A command that prints the upstream chart's own default values
      def show_values_command
        if oci?
          "helm show values #{url} --version #{version}"
        else
          "helm show values #{name} --repo #{url} --version #{version}"
        end
      end
    end

    attr_reader :slug, :versions, :metadata, :chart, :default_values, :dashboard_link, :docs_link

    def self.load(dir)
      versions = Dir.children(dir)
                    .select { |v| File.file?(File.join(dir, v, "metadata.yaml")) }
                    .sort_by { |v| version_key(v) }
                    .reverse
      return nil if versions.empty?

      new(File.basename(dir), dir, versions)
    end

    # Catalog versions are the upstream chart version, optionally followed by
    # a "-mdr.N" repackaging suffix, which sorts after the plain version
    # (unlike semver pre-releases).
    def self.version_key(version)
      base, suffix = version.split("-", 2)
      parts = (suffix || "").split(".").map { |p| p.match?(/\A\d+\z/) ? [1, p.to_i] : [0, p] }
      [base.split(".").map(&:to_i), suffix ? 1 : 0, parts]
    end

    def initialize(slug, dir, versions)
      @slug = slug
      @dir = dir
      @versions = versions
      @metadata = load_yaml_documents(File.join(version_dir, "metadata.yaml")).first || {}
      read_manifests
    end

    def version = versions.first
    def version_dir = File.join(@dir, version)
    def name = metadata["displayName"] || slug
    def description = metadata["description"].to_s
    def overview = metadata["overview"].to_s
    def categories = Array(metadata["category"])
    def category = categories.first || "general"
    def licensing = Array(metadata["licensing"])
    def scope = Array(metadata["scope"])
    def dependencies = Array(metadata["dependencies"])
    def support_link = metadata["supportLink"]
    def multiple_instances? = metadata["allowMultipleInstances"] == true
    def helm? = !chart.nil?

    # The metadata icon is a base64-encoded SVG
    def icon_data_uri
      icon = metadata["icon"].to_s.strip
      icon.empty? ? nil : "data:image/svg+xml;base64,#{icon}"
    end

    def initials
      name.scan(/\b[[:alnum:]]/).first(2).join.upcase
    end

    # Text matched by the search box on the index page
    def search_text
      [name, slug, description, *categories, chart&.name].compact.join(" ").downcase
    end

    private

    def load_yaml_documents(path)
      YAML.load_stream(File.read(path)).compact.select { |doc| doc.is_a?(Hash) }
    rescue Psych::Exception => e
      warn "warning: skipping #{path}: #{e.message}"
      []
    end

    # Scans every manifest in the version directory for the chart source and
    # other manifests
    def read_manifests
      docs = Dir.glob(File.join(version_dir, "**", "*.{yaml,yml}"))
                .reject { |f| File.basename(f) == "metadata.yaml" }
                .sort
                .flat_map { |f| load_yaml_documents(f) }

      sources = docs.select { |d| %w[HelmRepository OCIRepository].include?(d["kind"]) }
                    .to_h { |d| [d.dig("metadata", "name"), d] }
      release = docs.find { |d| d["kind"] == "HelmRelease" }
      @chart = release && chart_for(release, sources)

      configmaps = docs.select { |d| d["kind"] == "ConfigMap" }
      @default_values = configmaps.filter_map { |d| d.dig("data", "values.yaml") }.first&.sub(/\A---\s*\n/, "")
      @dashboard_link = dashboard_field(configmaps, "dashboardLink")
      @docs_link = dashboard_field(configmaps, "docsLink")
    end

    # The NKP dashboard entry is a ConfigMap, either a manifest of its own or
    # created by the chart from the default values (with Helm templating in
    # it, shown as "<global.domain>" and so on - see ArgoCD for an example).
    def dashboard_field(configmaps, key)
      value = configmaps.filter_map { |d| d.dig("data", key) }.first ||
              default_values.to_s[/^\s*#{key}:\s*"?([^"\n]+)"?\s*$/, 1]
      value&.gsub(/\{\{-?\s*\.Values\.([\w.]+)\s*-?\}\}/, '<\1>')
    end

    def chart_for(release, sources)
      spec = release["spec"] || {}
      if (ref = spec["chartRef"])
        source = sources[ref["name"]] or return nil
        Chart.new(name: source.dig("spec", "url").to_s.split("/").last,
                  url: source.dig("spec", "url"),
                  version: source.dig("spec", "ref", "tag") || source.dig("spec", "ref", "semver"),
                  type: :oci)
      elsif (chart_spec = spec.dig("chart", "spec"))
        source = sources[chart_spec.dig("sourceRef", "name")] or return nil
        url = source.dig("spec", "url")
        oci = url.to_s.start_with?("oci://")
        Chart.new(name: chart_spec["chart"],
                  url: oci ? "#{url.chomp('/')}/#{chart_spec['chart']}" : url,
                  version: chart_spec["version"],
                  type: oci ? :oci : :helm)
      end
    end
  end
end
