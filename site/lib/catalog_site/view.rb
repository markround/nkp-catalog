# frozen_string_literal: true

require "erb"
require "kramdown"
require "kramdown-parser-gfm"

module CatalogSite
  # The context templates are rendered in: `self` inside every template and
  # partial, so all of the helpers below are available to them.
  class View
    include ERB::Util

    attr_reader :catalog, :page_path

    # page_path is the output path of the page being rendered (for example
    # "apps/vault.html"), used to build relative links so the site works from
    # any base path, including file://.
    def initialize(templates_dir, catalog, page_path)
      @templates_dir = templates_dir
      @catalog = catalog
      @page_path = page_path
    end

    def config = catalog.config

    # Renders templates/<name>.html.erb inside templates/layout.html.erb
    def render_page(name, title:, nav: nil, **locals)
      content = render_file("#{name}.html.erb", locals)
      render_file("layout.html.erb", { content:, title:, nav: })
    end

    # Renders templates/partials/_<name>.html.erb
    def render(name, **locals)
      render_file(File.join("partials", "_#{name}.html.erb"), locals)
    end

    # A path relative to the site root, made relative to the current page
    def url(path)
      ("../" * page_path.count("/")) + path
    end

    def app_url(app) = url("apps/#{app.slug}.html")

    def icon(name, label: nil, css: "icon")
      aria = label ? %(role="img" aria-label="#{h(label)}") : %(aria-hidden="true")
      %(<svg class="#{css}" viewBox="0 0 24 24" #{aria}><path d="#{ICONS.fetch(name)}"/></svg>)
    end

    def external_link(href, text, css: nil)
      %(<a href="#{h(href)}"#{%( class="#{css}") if css} rel="noopener">#{h(text)}#{icon(:open_in_new, css: 'icon icon-inline')}</a>)
    end

    # Headings are demoted by one level by default, as overviews often start
    # with a "#" heading but sit under the page's own <h1>.
    def markdown(text, header_offset: 1)
      Kramdown::Document.new(
        text.to_s,
        input: "GFM",
        hard_wrap: false,
        header_offset:,
        auto_id_prefix: "md-",
        syntax_highlighter: nil
      ).to_html
    end

    def humanize(value)
      value.to_s.tr("-_", "  ").sub(/\A./, &:upcase)
    end

    private

    def render_file(relative_path, locals)
      template = ERB.new(File.read(File.join(@templates_dir, relative_path)), trim_mode: "-")
      template.filename = File.join(@templates_dir, relative_path)
      scope = binding
      locals.each { |k, v| scope.local_variable_set(k, v) }
      template.result(scope)
    end
  end
end
