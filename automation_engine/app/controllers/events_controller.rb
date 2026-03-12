class EventsController < ApplicationController
  def create
    event = Event.create!(event_params)
    render json: { status: "processed", event_id: event.id }, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def index
    events = Event.all
    render json: events
  end

  def show
    event = Event.find(params[:id])
    render json: event
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Event not found" }, status: :not_found
  end

  private

  def event_params
    params.require(:event).permit(:event_type, payload: {})
  end
end
