require "test_helper"

class ReportsControllerTest < ActionDispatch::IntegrationTest
  test "should get low_stock" do
    get reports_low_stock_url
    assert_response :success
  end

  test "should get export_csv" do
    get reports_export_csv_url
    assert_response :success
  end
end
