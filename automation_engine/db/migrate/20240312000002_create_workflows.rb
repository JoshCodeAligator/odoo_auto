class CreateWorkflows < ActiveRecord::Migration[7.0]
  def change
    create_table :workflows do |t|
      t.string :trigger, null: false
      t.jsonb :condition, default: {}
      t.jsonb :actions, default: []
      t.boolean :enabled, default: true
      t.timestamps
    end

    add_index :workflows, :trigger
    add_index :workflows, :enabled
  end
end
