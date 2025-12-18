# Unused Files Report

## Analysis Summary
- **Total Dart files analyzed**: 284
- **Files in use**: ~278
- **Potentially unused files**: 6

## Verified Unused Files

### 1. Backup Files (Safe to Delete)
These are backup versions of existing files and are not referenced anywhere:

#### `lib/features/home/presentation/pages/destination_page_backup.dart`
- **Status**: ✅ Confirmed unused
- **Reason**: Backup file, no references found in codebase
- **Note**: Active version exists as `destination_page.dart`

#### `lib/features/bookingpage/presentation/page/booking/widget/eta_list_view_widget_backup.dart`
- **Status**: ✅ Confirmed unused
- **Reason**: Backup file, no references found
- **Note**: Active version exists as `eta_list_view_widget.dart`

#### `lib/features/bookingpage/presentation/page/booking/widget/bottom/booking_bottom_widget_backup.dart`
- **Status**: ✅ Confirmed unused
- **Reason**: Backup file, no references found
- **Note**: Active version exists as `booking_bottom_widget.dart`

### 2. Unused Model Files

#### `lib/features/bookingpage/domain/models/add_tip_model.dart`
- **Status**: ✅ Confirmed unused
- **Reason**: No references to `AddTipModel` or `add_tip_model` found in codebase

#### `lib/features/account/domain/models/update_profile_model.dart`
- **Status**: ✅ Confirmed unused
- **Reason**: Only found in its own file definition, never imported or used elsewhere

### 3. Unused Widget Files

#### `lib/features/bookingpage/presentation/page/invoice/widget/custom_shape.dart`
- **Status**: ✅ Confirmed unused
- **Reason**: No references to `CustomShape` or `custom_shape` found in codebase

## False Positives (These files ARE used)

The following files were flagged by the initial scan but are actually in use:

1. **`lib/common/app_notification.dart`** - Exported via `lib/common/common.dart` (barrel file)
2. **`lib/common/common_setup.dart`** - Used directly in `lib/main.dart`
3. **`lib/core/network/base_response.dart`** - Exported via `lib/core/network/network.dart` (barrel file)

## Recommendations

### Safe to Delete Immediately:
1. All backup files (`*_backup.dart`)
2. `add_tip_model.dart`
3. `update_profile_model.dart`
4. `custom_shape.dart`

### Before Deleting:
- Verify these models/widgets are not used in any upcoming features
- Check if they're referenced in any documentation or comments
- Consider if they might be needed for future functionality

## Scripts Used
- `find_unused_files_improved.py` - BFS-based dependency analysis
- Manual verification via grep searches

## Notes
- Generated files (`.g.dart`) and test files were excluded from analysis
- The analysis follows imports and exports (barrel files) from entry point (`lib/main.dart`)
- Some files may be used dynamically (via strings) which is harder to detect automatically

