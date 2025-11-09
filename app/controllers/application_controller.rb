class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  def root
    redirect_to root_path_for(current_user)
  end

  protected

  def configure_permitted_parameters
    # Permit additional parameters for the sign-up process
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :department, :designation, :role, :password])
  end

  def root_path_for(user)
    user.admin? ? users_path : bills_path
  end

  def authorize_admin!
    unless current_user.admin?
      redirect_to root_path_for(current_user), flash: { errors: ["Access denied."] }
    end
  end

  def authorize_employee!
    unless current_user.employee?
      redirect_to root_path_for(current_user), flash: { errors: ["Access denied."] }
    end
  end

  def validate_page_params
    params[:page] = params[:page].to_i > 0 ? params[:page].to_i : 1
    params[:per_page] = params[:per_page].to_i > 0 ? params[:per_page].to_i : 10
    params[:per_page] = 100 if params[:per_page] > 100
  end
end
