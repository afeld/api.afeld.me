# Activate and configure extensions
# https://middlemanapp.com/advanced/configuration/#configuring-extensions

activate :autoprefixer do |prefix|
  prefix.browsers = "last 2 versions"
end

activate :directory_indexes
activate :livereload

# Otherwise the preview server looks up this machine's hostname over multicast DNS, which crashes it with EHOSTUNREACH where that's blocked
set :bind_address, "127.0.0.1"

# Layouts
# https://middlemanapp.com/basics/layouts/

# Per-page layout changes
page "/*.html", layout: "default"
page "/*", layout: false

# With alternative layout
# page '/path/to/file.html', layout: 'other_layout'

# Proxy pages
# https://middlemanapp.com/advanced/dynamic-pages/

# proxy(
#   '/this-page-has-no-template.html',
#   '/template-file.html',
#   locals: {
#     which_fake_page: 'Rendering a fake page with a local variable'
#   },
# )

# Helpers
# Methods defined in the helpers block are available in templates
# https://middlemanapp.com/basics/helper-methods/

# helpers do
#   def some_helper
#     'Helping'
#   end
# end

# Build-specific configuration
# https://middlemanapp.com/advanced/configuration/#environment-specific-settings

# configure :build do
#   activate :minify_css
#   activate :minify_javascript
# end

set :markdown, parse_block_html: true

# tilt 2.10 registers its own template for "html.erb", which outranks the one Middleman prefers for "erb". Without this, content_for repeats the layout's head.
::Tilt.prefer(::Middleman::Renderers::ERb::Template, "html.erb")
