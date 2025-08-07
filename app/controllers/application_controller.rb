class ApplicationController < ActionController::Base
  include Pagy::Backend # Add this line
  before_action :authenticate_user!
  rescue_from CanCan::AccessDenied do |exception|
    redirect_to root_path, alert: exception.message
  end
end