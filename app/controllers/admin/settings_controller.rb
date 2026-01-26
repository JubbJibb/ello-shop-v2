class Admin::SettingsController < ApplicationController
  before_action :set_setting

  def show
    # @setting is set by before_action
  end

  def edit
    # @setting is set by before_action
  end

  def update
    if @setting.update(setting_params)
      redirect_to admin_setting_path, notice: 'Settings updated successfully! ✅'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_setting
    @setting = Setting.instance
  end

  def setting_params
    params.require(:setting).permit(:pork_unit_price, :chicken_unit_price, :default_delivery_cost)
  end
end
