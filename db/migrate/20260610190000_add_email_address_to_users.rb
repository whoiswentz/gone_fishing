class AddEmailAddressToUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :email_address, :string

    # Usernames are unique case-insensitively, so derived addresses cannot collide.
    execute "UPDATE users SET email_address = lower(username) || '@example.com'"

    change_column_null :users, :email_address, false
    add_index :users, :email_address, unique: true
  end

  def down
    remove_column :users, :email_address
  end
end
