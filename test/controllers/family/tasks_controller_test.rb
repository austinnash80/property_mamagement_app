require "test_helper"

class Family::TasksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(email: "family-tasks@example.com", name: "Austin", password: "test-pass", role: "family")
    post login_path, params: { email: @user.email, password: "test-pass" }
    @list = Family::List.create!(name: "Home improvement")
    Family::Task.create!(list: @list, title: "Replace the faucet")
  end

  test "due date can be added, edited and cleared" do
    post family_tasks_path, params: { quick: 1, list: @list.id,
      family_task: { title: "Check budget", list_id: @list.id, due_on: "2027-01-05" } }
    task = @list.tasks.find_by!(title: "Check budget")
    assert_equal Date.new(2027, 1, 5), task.due_on
    get family_tasks_path(list: @list.id)
    assert_select "time[datetime='2027-01-05']", text: "Due Jan 5, 2027"
    assert_select "input[type=date][required]", count: 0
    patch family_task_path(task), params: { family_task: { due_on: "2027-01-10" } }
    assert_equal Date.new(2027, 1, 10), task.reload.due_on
    patch family_task_path(task), params: { family_task: { due_on: "" } }
    assert_nil task.reload.due_on
  end

  test "list switcher links existing lists and offers missing suggestions" do
    finance = Family::List.create!(name: "Finances")
    get family_tasks_path(list: @list.id)
    assert_select "nav[aria-label='Task lists']" do
      assert_select "a[href='#{family_tasks_path(list: finance.id)}']", text: "Finances"
      assert_select "input[type=submit][value='+ Finances']", count: 0
      assert_select "input[type=submit][value='+ Health & Wellness']"
    end
  end

  test "list quick add has accessible field names" do
    get family_tasks_path(list: @list.id)
    assert_select ".quick-task label[for=quick_task_title]", text: "Task name"
    assert_select "select[aria-label='Task list']"
    assert_select "select[aria-label='Assign to']"
    assert_select "input[aria-label='Tags']"
    assert_select ".tools input[type=search]", count: 1
    assert_select "#open .fa-task-title", text: "Replace the faucet"
    assert_select ".tools button[aria-pressed=true]", text: /Open/
  end

  test "a blank quick-add goes back to the list with the error and the tasks still showing" do
    post family_tasks_path, params: { quick: 1, list: @list.id, family_task: { title: " ", list_id: @list.id } }
    assert_redirected_to family_tasks_path(list: @list.id)

    follow_redirect!
    assert_select ".alert-danger", text: "Title can't be blank"
    assert_select ".fa-task-title", text: "Replace the faucet"
  end

  test "a blank quick-add from the overview goes back to the overview" do
    post family_tasks_path, params: { quick: 1, from: "overview", family_task: { title: "", list_id: @list.id } }
    assert_redirected_to family_todo_path

    follow_redirect!
    assert_select ".alert-danger", text: "Title can't be blank"
    assert_select ".fa-card-title", text: "Replace the faucet"
  end

  test "quick-add title boxes are required, so the browser stops an empty add" do
    get family_todo_path
    assert_select "input[name='family_task[title]'][required]"
    get family_tasks_path(list: @list.id)
    assert_select "input[name='family_task[title]'][required]"
  end

  test "quick-add still adds a task" do
    assert_difference -> { Family::Task.count }, 1 do
      post family_tasks_path, params: { quick: 1, list: @list.id, family_task: { title: "Patch the hallway", list_id: @list.id } }
    end
    assert_redirected_to family_tasks_path(list: @list.id)
  end
end
