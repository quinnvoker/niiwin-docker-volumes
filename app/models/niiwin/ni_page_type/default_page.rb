module Niiwin
  class NiPageType
    class DefaultPage < NiPageType
      def chinuk_id
        "8840e867-eef2-4389-8414-1bbd88bba494"
      end

      def data_fields
        {
          "files" => {
            "slug" => "files",
            "label" => "Page Files",
            "position" => 1,
            "required" => false,
            "field_type" => "files",
            "max_length" => -1,
            "min_length" => 0,
            "default_value" => []
          },
          "images" => {
            "slug" => "images",
            "label" => "Page Images",
            "position" => 2,
            "required" => false,
            "field_type" => "images",
            "max_length" => -1,
            "min_length" => 0,
            "default_value" => []
          },
          "hide_navbar" => {
            "slug" => "hide_navbar",
            "label" => "Hide Navbar",
            "options" => [],
            "position" => 4,
            "required" => false,
            "field_type" => "boolean",
            "description" => "Hide the Navbar",
            "default_value" => false
          },
          "hide_sidebar" => {
            "slug" => "hide_sidebar",
            "label" => "Hide Sidebar",
            "options" => [],
            "position" => 7,
            "required" => false,
            "field_type" => "boolean",
            "description" => "",
            "default_value" => false
          },
          "hide_page_name" => {
            "slug" => "hide_page_name",
            "label" => "Hide Page Name",
            "options" => [],
            "position" => 10,
            "required" => false,
            "field_type" => "boolean",
            "description" => "",
            "default_value" => false
          },
          "full_width_mode" => {
            "slug" => "full_width_mode",
            "label" => "Full Width Mode",
            "options" => [],
            "position" => 3,
            "required" => false,
            "field_type" => "boolean",
            "description" => "",
            "default_value" => false
          },
          "custom_page_name" => {
            "slug" => "custom_page_name",
            "label" => "Custom Page Name",
            "options" => [],
            "position" => 8,
            "required" => false,
            "field_type" => "string",
            "max_length" => -1,
            "min_length" => 0,
            "description" => "",
            "default_value" => ""
          },
          "hide_breadcrumbs" => {
            "slug" => "hide_breadcrumbs",
            "label" => "Hide Breadcrumbs",
            "options" => [],
            "position" => 6,
            "required" => false,
            "field_type" => "boolean",
            "description" => "",
            "default_value" => false
          },
          "hide_page_header" => {
            "slug" => "hide_page_header",
            "label" => "Hide Page Header",
            "options" => [],
            "position" => 5,
            "required" => false,
            "field_type" => "boolean",
            "description" => "",
            "default_value" => false
          },
          "header_background" => {
            "slug" => "header_background",
            "label" => "Header Background",
            "options" => [],
            "position" => 9,
            "required" => false,
            "field_type" => "images",
            "max_length" => 1,
            "min_length" => 0,
            "description" => "",
            "default_value" => []
          },
          "add_to_secondary_menu" => {
            "slug" => "add_to_secondary_menu",
            "label" => "Add to Secondary Menu",
            "options" => [],
            "position" => 11,
            "required" => false,
            "field_type" => "boolean",
            "description" => "",
            "default_value" => false
          }
        }
      end

      def handler
        "webpage"
      end
    end
  end
end
