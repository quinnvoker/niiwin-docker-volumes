class ApplicationController < ActionController::Base
  # DO NOT EDIT OR REMOVE ANYTHING IN THIS NIIWIN MANAGED SECTION
  include ManagedByNiiwin
  # DO NOT EDIT OR REMOVE ANYTHING IN THIS NIIWIN MANAGED SECTION

  # Without this fix responses to turbo_stream form requests don't work. At first we thought it is caused by this
  # HAML Turbo issue: https://github.com/hotwired/turbo-rails/issues/287. However, the issue has been resolved in the
  # version of HAML we're using. TODO: investigate what the real cause is.
  after_action do
    if request.env["HTTP_ACCEPT"] == "text/vnd.turbo-stream.html, text/html, application/xhtml+xml"
      self.content_type = "text/html; charset=utf-8"
    end
  end
end
