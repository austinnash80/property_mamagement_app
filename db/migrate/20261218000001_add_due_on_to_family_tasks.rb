class AddDueOnToFamilyTasks < ActiveRecord::Migration[6.1]
  def change
    add_column :family_tasks, :due_on, :date
  end
end
