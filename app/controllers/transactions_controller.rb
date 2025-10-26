class TransactionsController < ApplicationController
  def index
    @transactions = @user.transactions.order(created_at: :desc)
  end

  def new
    @transaction = Transaction.new
    @promotions = Promotion.active
      .where(promotion_type: "deposit_bonus")
      .where.not(id: @user.user_promotions.select(:promotion_id))
  end

  def create
    @transaction = @user.transactions.build(transaction_params)
    @transaction.status = "completed"

    bonus_amount = 0
    promotion = nil
    promo_error = nil

    if @transaction.transaction_type == "deposit"
      promotion = if params[:promotion_id].present?
        Promotion.find_by(id: params[:promotion_id])
      else
        Promotion.active
          .where(promotion_type: "deposit_bonus")
          .where.not(id: @user.user_promotions.select(:promotion_id))
          .where("min_deposit IS NULL OR min_deposit <= ?", @transaction.amount)
          .order(bonus_percentage: :desc, bonus_amount: :desc)
          .first
      end

      if promotion
        if @user.user_promotions.where(promotion: promotion).exists?
          promo_error = "You have already claimed this promotion."
        elsif !promotion.active? || Time.current < promotion.start_date || Time.current > promotion.end_date
          promo_error = "This promotion is no longer available."
        elsif promotion.min_deposit.present? && @transaction.amount < promotion.min_deposit
          promo_error = "Minimum deposit of #{helpers.number_to_currency(promotion.min_deposit)} required for this promotion."
        else
          bonus_amount = promotion.calculate_bonus(@transaction.amount)
        end
      end
    end

    if promo_error
      @transaction.errors.add(:base, promo_error)
      @promotions = Promotion.active
        .where(promotion_type: "deposit_bonus")
        .where.not(id: @user.user_promotions.select(:promotion_id))
      render :new, status: :unprocessable_entity
      return
    end

    ActiveRecord::Base.transaction do
      if @transaction.save
        if promotion && bonus_amount > 0
          @user.user_promotions.create!(
            promotion: promotion,
            claimed_at: Time.current,
            deposit_amount: @transaction.amount,
            bonus_received: bonus_amount,
            status: "active"
          )

          @user.transactions.create!(
            transaction_type: "deposit",
            amount: bonus_amount,
            status: "completed",
            bonus: true,
            notes: "Promotion bonus: #{promotion.title}"
          )
        end

        redirect_to transactions_path, notice: "#{@transaction.transaction_type.titleize} successful! Reference: #{@transaction.reference_number}#{bonus_amount > 0 ? " (Bonus: #{helpers.number_to_currency(bonus_amount)})" : ""}"
      else
        @promotions = Promotion.active
          .where(promotion_type: "deposit_bonus")
          .where.not(id: @user.user_promotions.select(:promotion_id))
        render :new, status: :unprocessable_entity
      end
    end
  end

  private

  def transaction_params
    params.require(:transaction).permit(:transaction_type, :amount, :notes)
  end
end
