class EventsController < ApplicationController
  def show
    @event = Event.find(params[:id])

    @head_to_head = Event.where(status: "finished")
                         .where("(home_team = ? AND away_team = ?) OR (home_team = ? AND away_team = ?)",
                                @event.home_team, @event.away_team, @event.away_team, @event.home_team)
                         .order(start_time: :desc)
                         .limit(10)

    @home_team_recent = Event.where(status: "finished")
                             .where("home_team = ? OR away_team = ?", @event.home_team, @event.home_team)
                             .order(start_time: :desc)
                             .limit(5)

    @away_team_recent = Event.where(status: "finished")
                             .where("home_team = ? OR away_team = ?", @event.away_team, @event.away_team)
                             .order(start_time: :desc)
                             .limit(5)
  end
end
