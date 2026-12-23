class AllowUsersWithoutIdentification < ActiveRecord::Migration[8.0]
  def change
    change_column_null :users, :identification_number, true
    change_column_null :users, :identification_type, true
    change_column_default :users, :identification_type, from: 0, to: nil

    # Type and number must be both filled or both empty
    add_check_constraint :users,
      "(identification_type IS NULL) = (identification_number IS NULL)",
      name: "users_identification_complete"
  end
end