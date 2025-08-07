require "test_helper"

class InventoryLogsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get inventory_logs_index_url
    assert_response :success
  end
end
