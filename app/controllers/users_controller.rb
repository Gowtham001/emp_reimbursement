class UsersController < ApplicationController
  before_action :authorize_admin!, only: [:index, :fetch_users, :create, :update, :destroy]
  before_action :validate_fetch_users_params, only: [:fetch_users]
  before_action :validate_admin_action, only: [:show, :edit, :update, :destroy]
  before_action :validate_create_update_params, only: [:create, :update]
  before_action :set_default_password, only: [:create]

  def index; end

  def fetch_users
    users = User.where(role: params[:role])
    users = users.where(department: params[:department]) if params[:department].present?
    users = users.where(designation: params[:designation]) if params[:designation].present?

    total_count = users.count

    users = users.where("email ILIKE :text OR first_name ILIKE :text OR last_name ILIKE :text", 
                          text: "%#{params[:text]}%") if params[:text].present?

    filtered_count = users.count
    users = apply_sorting(users)
    users = users.paginate(page: params[:page], per_page: params[:per_page])
                 .select(:id, :first_name, :last_name, :email, :department, :designation)

    render json: {
      data: users.map { serialize_user(_1) },
      recordsTotal: total_count,
      recordsFiltered: filtered_count,
      draw: params[:draw].to_i
    }
  end

  def new; end

  def create
    user = User.new(user_params)
    if user.save
      redirect_to user_path(user)
    else
      redirect_to new_user_path, flash: { errors: user.errors.full_messages }
    end
  end

  def edit; end

  def show; end

  def update
    if @user.update(user_params)
      redirect_to user_path(@user)
    else
      redirect_to edit_user_path(@user), flash: { errors: @user.errors.full_messages }
    end
  end

  def destroy
    if @user.destroy
      redirect_to users_path
    else
      redirect_to user_path(@user), flash: { errors: @user.errors.full_messages }
    end
  end

  private

  def validate_fetch_users_params
    params[:role] = 'employee'
    
    %w[department designation].each do |param|
      next unless params[param].present?
      next if User.send(param.pluralize).keys.include?(params[param])
      
      params.delete(param)
    end
    
    if params[:order].present?
      permitted_order = {}
      params[:order].each { |key, value| permitted_order[key.to_s] = value.permit(:column, :dir).to_h }
      params[:order] = permitted_order
    end
    
    validate_page_params
  end

  def validate_admin_action
    @user = User.find_by(id: params[:id])
    if @user.blank?
      flash[:errors] = ["User not found."]
    elsif @user.admin?
      flash[:errors] = ["Cannot perform this action."]
    end

    redirect_to users_path if flash[:errors].present?
  end

  def validate_create_update_params
    flash[:errors] = []
    %w[first_name last_name email].each do |param|
      next if params['user'][param].present?

      flash[:errors] << "#{param.humanize} can't be blank."
    end

    %w[department designation].each do |param|
      next if params['user'][param].in?(User.send(param.pluralize).keys)

      flash[:errors] << "#{param.humanize} is invalid"
    end

    redirect_to request_referrer if flash[:errors].any?
  end

  def set_default_password
    params[:user][:password] = '01-' + params[:user][:email] + '-10'
  end

  def user_params
    params['user'].permit(:first_name, :last_name, :email, :password, :department, :designation)
  end

  def apply_sorting(users)
    return users unless params[:order].present?

    column_map = {
      '0' => %w[first_name last_name],
      '1' => ['email'],
      '2' => ['department'],
      '3' => ['designation']
    }

    order_params = {}
    params[:order].each { |key, value| order_params[key.to_s] = value.permit(:column, :dir).to_h }
    
    order_clauses = order_params.sort_by { |key, _| key.to_i }
                                 .map { |_key, value| value }
                                 .filter_map do |order_info|
      next unless (columns = column_map[order_info['column'].to_s])
      
      direction = %w[asc desc].include?((order_info['dir'] || 'asc').downcase) ? order_info['dir'].downcase : 'asc'
      columns.map { |col| "#{col} #{direction}" }
    end.flatten

    order_clauses.any? ? users.reorder(*order_clauses) : users
  end

  def serialize_user(user)
    {
      id: user.id,
      name: user.name.titleize,
      email: user.email,
      department: user.department.titleize,
      designation: user.designation.titleize
    }
  end
end