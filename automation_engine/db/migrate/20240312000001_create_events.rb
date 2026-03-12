class CreateEvents < ActiveRecord::Migration[7.0]
  def change
    create_table :events do |t|
      t.string :event_type, null: false
      t.jsonb :payload, default: {}
      t.timestamps
    end

    add_index :events, :event_type
  end
end
