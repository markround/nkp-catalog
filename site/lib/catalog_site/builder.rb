# frozen_string_literal: true

require "fileutils"

module CatalogSite
  # Writes the whole site into the output directory, which is emptied first.
  class Builder
    SITE_DIR = File.expand_path("../..", __dir__)

    def initialize(root:, output:, config: File.join(SITE_DIR, "config.yml"))
      @root = root
      @output = output
      @catalog = Catalog.new(root, config)
      @templates = File.join(SITE_DIR, "templates")
    end

    def build
      FileUtils.rm_rf(@output)
      FileUtils.mkdir_p(File.join(@output, "apps"))

      write("index.html", "index", title: nil, nav: :apps)
      write("install.html", "install", title: "Installation", nav: :install)
      write("changelog.html", "changelog", title: "Changelog", nav: :changelog)
      @catalog.applications.each do |app|
        write("apps/#{app.slug}.html", "application", title: app.name, nav: :apps, app:)
      end

      FileUtils.cp_r(File.join(SITE_DIR, "assets"), @output)
      # Serve files as-is if published from a branch, rather than via Jekyll
      FileUtils.touch(File.join(@output, ".nojekyll"))

      puts "Built #{@catalog.applications.size} applications into #{@output}"
    end

    private

    def write(path, template, **locals)
      html = View.new(@templates, @catalog, path).render_page(template, **locals)
      File.write(File.join(@output, path), html)
    end
  end
end
