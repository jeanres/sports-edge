class Api::BetsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def index
    user = User.find(params[:user_id])
    bets = user.bets.includes(odd: { market: :event }).order(created_at: :desc).limit(50)

    render json: bets.as_json(
      include: {
        odd: {
          include: {
            market: {
              include: :event
            }
          }
        }
      }
    )
  end

  def create
    user = User.find(params[:user_id])
    odd = Odd.find(params[:odd_id])

    bet = user.bets.build(
      odd: odd,
      amount: params[:amount],
      status: "pending"
    )

    if bet.save
      bet_data = bet.as_json.merge(
        odd: odd.as_json.merge(
          market: odd.market.as_json.merge(
            event: odd.market.event.as_json
          )
        )
      )
      render json: bet_data, status: :created
    else
      render json: { errors: bet.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
