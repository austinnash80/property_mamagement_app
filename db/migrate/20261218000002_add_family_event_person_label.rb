class AddFamilyEventPersonLabel < ActiveRecord::Migration[6.1]
  def change
    add_column :family_events, :person_label, :string
  end
end
