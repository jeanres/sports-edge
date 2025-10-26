class Admin::EventsController < ApplicationController
  before_action :set_event, only: [ :show, :edit, :update, :finish, :settle ]

  def index
    @pagy, @events = pagy(Event.order(start_time: :desc), items: 20)
    @live_events = Event.where(status: "live").count
    @upcoming_events = Event.where(status: "upcoming").count
    @finished_events = Event.where(status: "finished").count
    @sports = Event.distinct.pluck(:sport)
  end

  def show
    @pending_bets = @event.bets.pending.count
    @total_stake = @event.bets.pending.sum(:amount)
  end

  def edit
  end

  def update
    if @event.update(event_params)
      redirect_to admin_event_path(@event), notice: "Event updated successfully"
    else
      render :edit
    end
  end

  def finish
    if @event.update(finish_params.merge(status: "finished"))
      redirect_to admin_event_path(@event), notice: "Event marked as finished. Click 'Settle Bets' to process payouts."
    else
      redirect_to admin_event_path(@event), alert: "Failed to finish event: #{@event.errors.full_messages.join(', ')}"
    end
  end

  def settle
    @event.settle_bets!
    redirect_to admin_event_path(@event), notice: "All bets settled successfully!"
  rescue => e
    redirect_to admin_event_path(@event), alert: "Failed to settle bets: #{e.message}"
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:home_team, :away_team, :sport, :start_time, :status, :home_score, :away_score)
  end

  def finish_params
    params.require(:event).permit(:home_score, :away_score)
  end
end
