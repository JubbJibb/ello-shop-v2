require "test_helper"

class Admin::CostCategoriesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_cost_categories_url
    assert_response :success
  end

  test "should get new" do
    get new_admin_cost_category_url
    assert_response :success
  end

  test "should create cost category" do
    assert_difference("CostCategory.count", 1) do
      post admin_cost_categories_url, params: {
        cost_category: {
          name: "test_new_category",
          category_type: "packaging",
          display_name: "Test New Category",
          active: true,
          position: 1
        }
      }
    end
    assert_redirected_to admin_setting_path(anchor: "categories")
  end

  test "should get edit" do
    get edit_admin_cost_category_url(cost_categories(:one))
    assert_response :success
  end

  test "should update cost category" do
    patch admin_cost_category_url(cost_categories(:one)), params: {
      cost_category: { display_name: "Updated Display Name" }
    }
    assert_redirected_to admin_setting_path(anchor: "categories")
  end

  test "should destroy cost category" do
    category = cost_categories(:two)
    assert_difference("CostCategory.count", -1) do
      delete admin_cost_category_url(category)
    end
    assert_redirected_to admin_setting_path(anchor: "categories")
  end
end
