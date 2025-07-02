require "liquid/yikesite_filters"
require "liquid/niiwin_head_styles"
require "liquid/niiwin_head_scripts"

Rails.application.config.to_prepare do
  # Custom Liquid tags are loaded here
  Dir.glob(Rails.root.join("lib", "liquid", "*.rb")).sort.each do |filename|
    require_dependency filename
  end
end

require "liquid/debug" if Rails.env.development?
