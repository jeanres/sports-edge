class Admin::PromotionsController < ApplicationController
  before_action :set_promotion, only: [ :show, :edit, :update, :destroy ]

  def index
    @promotions = Promotion.order(created_at: :desc)
  end

  def show
    @user_promotions = @promotion.user_promotions.includes(:user).order(created_at: :desc)
    @total_bonus_given = @user_promotions.sum(:bonus_amount)
  end

  def new
    @promotion = Promotion.new
  end

  def create
    @promotion = Promotion.new(promotion_params)

    if @promotion.save
      redirect_to admin_promotion_path(@promotion), notice: "Promotion created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @promotion.update(promotion_params)
      redirect_to admin_promotion_path(@promotion), notice: "Promotion updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @promotion.destroy
    redirect_to admin_promotions_path, notice: "Promotion deleted successfully."
  end

  private

  def set_promotion
    @promotion = Promotion.find(params[:id])
  end

  def promotion_params
    params.require(:promotion).permit(:title, :description, :promotion_type, :min_deposit, :bonus_amount, :bonus_percentage, :max_bonus, :active, :start_date, :end_date)
  end
end
