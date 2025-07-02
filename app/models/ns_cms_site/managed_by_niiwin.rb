#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsCmsSite
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin

    included do
      serialize :data, coder: NiPostgresJsonbHashSerializer
      serialize :theme_data_fields, coder: NiPostgresJsonbHashSerializer

      has_many :resources, class_name: "NsCmsSiteResource", foreign_key: :ns_cms_site_id, inverse_of: :ns_cms_site, dependent: :destroy
    end

    class_methods do
      def current
        # For now we are setting DB state such that there is only ever one record for NsCmsSite
        NsCmsSite.first
      end
    end

    def activedata
      @activedata ||= Chinuk::ActiveData.new(self, self)
    end

    def allowed_resources
      NsCmsSiteResource.all
    end

    def cdn_enabled?
      site.data[:image_cdn_url].present?
    end

    def cdn_url
      site.data[:image_cdn_url]
    end

    def data_fields
      theme_data_fields
    end

    def default_language
      "en"
    end

    def invalidate_cache!
      touch
    end

    def resource_cache_key
      resources_signature = resources.pluck(:updated_at, :title, :description).map(&:to_s).join("/")
      "resources/#{id}-#{updated_at}-#{resources.count}-#{Digest::SHA1.hexdigest(resources_signature)}"
    end

    def resource_files
      Rails.cache.fetch("#{resource_cache_key}/resource_files", expires_in: 5.minutes) do
        resources.collect { |r|
          if !r.resource.image? &&
              r.resource.content_type != "application/javascript" &&
              r.resource.content_type != "text/css"
            r.resource
          end
        }.compact
      end
    end

    def resource_images
      Rails.cache.fetch("#{resource_cache_key}/resource_images", expires_in: 5.minutes) do
        resources.collect { |r| r.resource if r.resource.image? }.compact
      end
    end

    def resource_javascripts
      Rails.cache.fetch("#{resource_cache_key}/resource_javascripts", expires_in: 5.minutes) do
        resources.collect { |r| r.resource if r.resource.content_type == "application/javascript" }.compact
      end
    end

    def resource_stylesheets
      Rails.cache.fetch("#{resource_cache_key}/resource_stylesheets", expires_in: 5.minutes) do
        resources.collect { |r| r.resource if r.resource.content_type == "text/css" }.compact
      end
    end

    def settings_data_fields
      output = {}
      # build a new hash for the site_settings based on the flattened hash in the site data
      site.data_fields.each do |key, value|
        group = value[:group]
        next if group.nil?
        output[group] ||= {}
        output[group][key] = value
      end

      output.sort.to_h
    end

    def site
      self
    end

    def to_liquid
      Niiwin::NiCmsDrop.new(self)
    end

    def update_data(data)
      # for each key and value, get the data type from the data_fields, then update the value in the theme_config hash converting it where necessary based upon the data type
      data.each do |key, value|
        data[key] = case data_fields.dig(key, :field_type)
        when "boolean"
          ActiveRecord::Type::Boolean.new.cast(value)
        when "string"
          value
        when "images"
          value
        when "files"
          value
        else
          value
        end
      end
    end

    def prevent_xss_attrs
      [
        :legacy_site_url,
        :legacy_url,
        :name,
        :page_body_format,
        :time_zone
      ]
    end
  end
end
