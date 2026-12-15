class ManifestsController < ApplicationController
  skip_before_action :check_for_terms_acceptance!, :store_user_location

  def show
    render json: helpers.web_app_manifest, content_type: "application/manifest+json"
  end
end
