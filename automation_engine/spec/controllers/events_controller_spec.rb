require "rails_helper"

describe EventsController do
  describe "POST #create" do
    it "creates an event and triggers automation" do
      params = {
        event: {
          event_type: "sale_order_created",
          payload: { order_id: 25, amount: 6200 }
        }
      }

      expect {
        post :create, params: params
      }.to change(Event, :count).by(1)

      expect(response).to have_http_status(:created)
    end
  end

  describe "GET #index" do
    it "returns all events" do
      Event.create!(event_type: "sale_order_created", payload: {})
      get :index
      expect(response).to have_http_status(:ok)
    end
  end
end
