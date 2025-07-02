#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsCmsSiteResource
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin
    include NsCmsResourceMixin

    included do
      belongs_to :ns_cms_site, class_name: "NsCmsSite", foreign_key: :ns_cms_site_id, inverse_of: :resources, optional: true

      has_one_attached :resource do |attachable|
        attachable.variant :thumb, resize_to_limit: [150, 150]
      end
    end

    def template_git_url
      case resource.content_type
      when "application/javascript"
        Niiwin::GitUtils.github_url_for_site_javascript(filename)
      when "text/css"
        Niiwin::GitUtils.github_url_for_site_stylesheet(filename)
      else
        ""
      end
    end

    def prevent_xss_attrs
      [
        :description,
        :resource_id,
        :title,
        :type
      ]
    end
  end
end
