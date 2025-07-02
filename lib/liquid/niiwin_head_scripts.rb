module Liquid
  class NiiwinHeadScripts < Liquid::Tag
    def render(context)
      Rails.logger.info("@@@@ render niiwin head scripts...")
      timestamp = Time.current.getutc.to_i

      js_resource_scripts = Chinuk::ResourceTools.combine_js_files(Rails.root.join("public", "block_javascripts", "page_block").to_s)
      output = Uglifier.compile(js_resource_scripts, harmony: true)

      Rails.logger.info("@@@@ render niiwin head scripts OUTPUT: #{output}")

      javascript_path = Rails.root.join("public", "javascripts").to_s
      FileUtils.mkdir_p(javascript_path) unless File.directory?(javascript_path)
      File.write("#{javascript_path}/site-min.js", output)

      "<script defer src='/javascripts/site-min.js?#{timestamp}'></script>"
    end
  end
end

Liquid::Template.register_tag("head_scripts", Liquid::NiiwinHeadScripts)
