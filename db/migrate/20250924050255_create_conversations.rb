class CreateConversations < ActiveRecord::Migration[6.1]
  def change
    create_table :conversations do |t|
      t.text :prompt
      t.text :response
      t.timestamps
    end
  end
end