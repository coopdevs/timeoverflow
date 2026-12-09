class AddTimeUnitToOrganizations < ActiveRecord::Migration[7.0]
  def change
    add_column :organizations, :time_unit, :jsonb, default: {}, null: false
  end
end
