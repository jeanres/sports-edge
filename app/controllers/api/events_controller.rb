class Api::EventsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def index
    events = Event.includes(markets: :odds)
                  .where(status: params[:status] || %w[upcoming live])
                  .order(:start_time)
                  .limit(50)

    render json: events.as_json(
      include: {
        markets: {
          include: {
            odds: { only: [ :id, :name, :value, :status ] }
          }
        }
      }
    )
  end

  def show
    event = Event.includes(markets: :odds).find(params[:id])

    render json: event.as_json(
      include: {
        markets: {
          include: {
            odds: { only: [ :id, :name, :value, :status ] }
          }
        }
      }
    )
  end
end
