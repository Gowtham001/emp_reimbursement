class BillsController < ApplicationController
  before_action :authorize_employee!, only: [:new, :create]
  before_action :authorize_admin!, only: [:show, :update_status]
  before_action :validate_fetch_bills_params, only: [:fetch_bills]
  before_action :validate_bill, only: [:show, :update_status]

  def index; end

  def fetch_bills
    bills = current_user.fetch_accessible_bills
    bills = bills.where(status: params[:status]) if params[:status].present?
    total_submitted = bills.sum(:amount)
    total_approved = bills.where(status: 'approved').sum(:amount)
    total_count = bills.count

    bills = apply_sorting(bills)
    bills = bills.includes(:user)
                 .paginate(page: params[:page], per_page: params[:per_page])
                 .select(:id, :user_id, :amount, :status, :created_at, :category)

    render json: { data: bills.map{ serialize_bills(_1) },
                   total_submitted:,
                   total_approved:,
                   recordsTotal: total_count,
                   recordsFiltered: total_count,
                   draw: params[:draw].to_i }
  end

  def new; end

  def create
    @bill = current_user.bills.new(bill_params)

    if @bill.save
      redirect_to bills_path
    else
      redirect_to new_bill_path, flash: { errors: @bill.errors.full_messages }
    end
  end

  def show; end

  def update_status
    if @bill.update(status: params[:status])
      redirect_to bill_path(@bill)
    else
      redirect_to bill_path(@bill), flash: { errors: @bill.errors.full_messages }
    end
  end

  private

  def validate_fetch_bills_params
    if params[:status].present? && !Bill.statuses.keys.include?(params[:status])
      params.delete(:status)
    end
  
    validate_page_params
  end

  def validate_bill
    @bill = Bill.find_by(id: params[:id])

    unless @bill
      redirect_to bills_path, flash: { errors: ["Bill not found"] }
      return
    end

    if Bill.statuses.keys.exclude?(params[:status]) && action_name == 'update_status'
      redirect_to bill_path(@bill), flash: { errors: ["Invalid status"] }
    end
  end

  def apply_sorting(bills)
    return bills unless params[:order].present?

    column_map = {
      '0' => ['category'],
      '1' => ['amount'],
      '2' => ['created_at'],
      '5' => ['status']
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

    order_clauses.any? ? bills.reorder(*order_clauses) : bills
  end

  def serialize_bills(bill)
    {
      id: bill.id,
      type: bill.category.titleize,
      amount: bill.amount,
      status: bill.status,
      created_at: bill.created_at,
      user_name: bill.user.name.titleize,
      department: bill.user.department.titleize
    }
  end

  def bill_params
    params.require(:bill).permit(:amount, :category)
  end
end