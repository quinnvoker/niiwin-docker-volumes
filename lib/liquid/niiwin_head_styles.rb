module Liquid
  class NiiwinHeadStyles < Liquid::Tag
    def render(context)
      Rails.logger.info("@@@@ render niiwin head styles...")
      timestamp = Time.current.getutc.to_i

      css_resource_scripts = Chinuk::ResourceTools.combine_css_files(Rails.root.join("public", "block_stylesheets", "page_block").to_s)
      output = SassC::Engine.new(css_resource_scripts, style: :compressed).render

      stylesheet_path = Rails.root.join("public", "stylesheets").to_s
      FileUtils.mkdir_p(stylesheet_path) unless File.directory?(stylesheet_path)
      File.write("#{stylesheet_path}/site-min.css", output)

      %(<link rel="preload" href="/stylesheets/site-min.css?#{timestamp}" as="style" onload="this.onload=null;this.rel='stylesheet'">
      <noscript><link rel="stylesheet" href="/stylesheets/site-min.css?#{timestamp}"></noscript>)
    end
  end
end

Liquid::Template.register_tag("head_styles", Liquid::NiiwinHeadStyles)
