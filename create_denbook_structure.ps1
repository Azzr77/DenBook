# ==========================================================
# DENBOOK PROJECT STRUCTURE
# Version 1.0
# ==========================================================

Write-Host ""
Write-Host "Creating DenBook project structure..."
Write-Host ""

$folders = @(
"assets",
"assets/fonts",
"assets/icons",
"assets/images",

"lib",

"lib/core",
"lib/core/database",
"lib/core/services",
"lib/core/theme",
"lib/core/utils",

"lib/features",

"lib/features/splash",

"lib/features/setup",

"lib/features/login",

"lib/features/dashboard",
"lib/features/dashboard/widgets",

"lib/features/customers",
"lib/features/customers/widgets",

"lib/features/transactions",
"lib/features/transactions/widgets",

"lib/features/payments",
"lib/features/payments/widgets",

"lib/features/reports",

"lib/features/settings",

"lib/features/users",

"lib/shared",
"lib/shared/models",
"lib/shared/widgets",

"lib/routes",

"test"
)

foreach ($folder in $folders)
{
    New-Item -ItemType Directory -Force -Path $folder | Out-Null
}

$files = @(

"lib/app.dart",
"lib/main.dart",

"lib/routes/app_router.dart",

"lib/core/theme/app_theme.dart",

"lib/core/database/database_helper.dart",
"lib/core/database/tables.dart",
"lib/core/database/migrations.dart",

"lib/core/services/backup_service.dart",
"lib/core/services/preferences_service.dart",
"lib/core/services/printing_service.dart",
"lib/core/services/auth_service.dart",

"lib/core/utils/constants.dart",
"lib/core/utils/helpers.dart",
"lib/core/utils/formatters.dart",

"lib/shared/models/business.dart",
"lib/shared/models/user.dart",

"lib/shared/widgets/app_button.dart",
"lib/shared/widgets/app_card.dart",
"lib/shared/widgets/app_dialog.dart",
"lib/shared/widgets/app_textfield.dart",
"lib/shared/widgets/loading_widget.dart",

"lib/features/splash/splash_screen.dart",

"lib/features/setup/setup_screen.dart",
"lib/features/setup/setup_provider.dart",

"lib/features/login/login_screen.dart",
"lib/features/login/login_provider.dart",

"lib/features/dashboard/dashboard_screen.dart",
"lib/features/dashboard/dashboard_provider.dart",

"lib/features/customers/customer.dart",
"lib/features/customers/customer_provider.dart",
"lib/features/customers/customer_repository.dart",
"lib/features/customers/customer_list_screen.dart",
"lib/features/customers/customer_form_screen.dart",

"lib/features/transactions/transaction.dart",
"lib/features/transactions/transaction_item.dart",
"lib/features/transactions/transaction_provider.dart",
"lib/features/transactions/transaction_repository.dart",
"lib/features/transactions/new_transaction_screen.dart",

"lib/features/payments/payment.dart",
"lib/features/payments/payment_provider.dart",
"lib/features/payments/payment_repository.dart",
"lib/features/payments/payment_screen.dart",

"lib/features/reports/reports_screen.dart",

"lib/features/settings/settings_screen.dart",

"lib/features/users/user_management_screen.dart"
)

foreach ($file in $files)
{
    if (!(Test-Path $file))
    {
        New-Item -ItemType File -Path $file | Out-Null
    }
}

Write-Host ""
Write-Host "========================================="
Write-Host " DenBook structure created successfully."
Write-Host "========================================="
Write-Host ""