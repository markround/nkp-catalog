# frozen_string_literal: true

require "yaml"

module CatalogSite
  class Catalog
    attr_reader :root, :config, :applications

    def initialize(root, config_path)
      @root = root
      @config = YAML.safe_load_file(config_path)
      apps_dir = File.join(root, config.fetch("applications_dir"))
      @applications = Dir.children(apps_dir)
                         .map { |d| File.join(apps_dir, d) }
                         .select { |d| File.directory?(d) }
                         .filter_map { |d| Application.load(d) }
                         .sort_by { |a| a.name.downcase }
      @by_slug = applications.to_h { |a| [a.slug, a] }
    end

    def [](slug) = @by_slug[slug]
    def title = config.fetch("title")
    def repository_url = config.fetch("repository_url")
    def branch = config.fetch("branch", "main")

    # [[category, count], ...] sorted by name
    def categories
      applications.flat_map(&:categories).tally.sort
    end

    def required_by(app)
      applications.select { |a| a.dependencies.include?(app.slug) }
    end

    def source_url(app, version = app.version, ref: branch)
      "#{repository_url}/tree/#{ref}/#{config.fetch('applications_dir')}/#{app.slug}/#{version}"
    end

    def changelog_markdown
      path = File.join(root, config.fetch("changelog"))
      File.exist?(path) ? File.read(path) : ""
    end

    # The newest released version in the changelog ("## [x.y.z] - date"),
    # ignoring the [Unreleased] section. Can be overridden for builds of a tag.
    def release_tag
      @release_tag ||= ENV["CATALOG_TAG"] || changelog_markdown[/^## \[(\d[^\]]*)\]/, 1]
    end

    def release_date
      return nil unless release_tag

      changelog_markdown[/^## \[#{Regexp.escape(release_tag)}\] - (\S+)/, 1]
    end

    # The re-formatted changelog
    def changelog_for_site
      current_tag = nil
      changelog_markdown.sub(/\A# .*\n/, "").each_line.map do |line|
        current_tag = Regexp.last_match(1) if line =~ /^## \[(\d[^\]]*)\]/
        line.gsub(%r{\]\(#{Regexp.escape(config.fetch('applications_dir'))}/([^/)]+)/([^/)]+)/?\)}) do
          app = self[Regexp.last_match(1)]
          version = Regexp.last_match(2)
          if app && app.version == version
            "](apps/#{app.slug}.html)"
          elsif app
            "](#{source_url(app, version, ref: current_tag || branch)})"
          else
            Regexp.last_match(0)
          end
        end
      end.join
    end
  end
end
