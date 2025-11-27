# Gate Monitor App - User Manual

## Table of Contents
1. [Introduction](#introduction)
2. [Getting Started](#getting-started)
3. [Main Features](#main-features)
4. [Adding a Guest Entry](#adding-a-guest-entry)
5. [Managing Guest Status](#managing-guest-status)
6. [Viewing History](#viewing-history)
7. [Opening the Gate](#opening-the-gate)
8. [Settings](#settings)
9. [Troubleshooting](#troubleshooting)

---

## Introduction

The Gate Monitor App is a mobile application designed to help you manage guest entries and control gate access. The app allows you to:

- Record guest entries with their details
- Track guest status (BEACH or CONDO)
- View entry history
- Open the gate remotely via HTTP
- Manage settings

---

## Getting Started

### Installation

1. Install the APK file on your Android device
2. If prompted, enable "Install from Unknown Sources" in your device settings
3. Open the app after installation

### First Launch

When you first open the app:
- The app will automatically set up the database
- You'll see an empty guest list
- All settings will be set to default values

---

## Main Features

### Main Screen Layout

The main screen consists of:

1. **App Bar** (Top):
   - App title: "Gate Monitor"
   - History icon (clock) - View all entries
   - Settings icon (gear) - Configure app settings
   - Red "Open Gate" button - Trigger gate opening

2. **Guest Entry Form** (Top section):
   - Input fields for adding new guests
   - Blue "Add Guest" button

3. **Guest List** (Bottom section):
   - Displays today's guest entries
   - Shows guest name, apartment, person count
   - Status label (BEACH or CONDO)
   - Toggle switch for changing status

---

## Adding a Guest Entry

### Steps:

1. **Fill in Guest Name**
   - Tap the "Guest Name" field
   - Enter the guest's full name
   - This field is required

2. **Enter Apartment Number**
   - Tap the "Apartment" field
   - Enter the apartment number or identifier
   - This field is required

3. **Specify Person Count**
   - Tap the "Person Count" field
   - Enter the number of people (must be 1 or more)
   - This field is required

4. **Submit the Entry**
   - Tap the blue "Add Guest" button
   - The form will clear automatically
   - The new entry will appear in the guest list below

### Default Status

- All new guest entries are automatically set to **BEACH** status
- You can change the status later using the toggle switch

---

## Managing Guest Status

### Understanding Status Labels

Each guest entry displays a status label next to the toggle switch:

- **BEACH** (in blue) - Guest is at the beach
- **CONDO** (in grey) - Guest is at the condo

### Changing Status

1. **Locate the guest entry** in the list
2. **Tap the toggle switch** to change status:
   - Switch ON = BEACH status
   - Switch OFF = CONDO status
3. The status label will update automatically

### Viewing Entry Details

- **Tap anywhere on a guest entry** to view full details
- A dialog will show:
  - Guest name
  - Apartment number
  - Person count
  - Current status
  - Entry timestamp

---

## Viewing History

### Accessing History

1. Tap the **History icon** (clock) in the top right corner
2. A dialog will open showing all guest entries

### History Features

- **Sorted by Date**: Most recent entries appear first
- **Status Badges**: Each entry shows a colored badge:
  - Blue badge = BEACH
  - Grey badge = CONDO
- **Complete Information**: Shows all entry details including timestamp
- **Empty State**: If no entries exist, you'll see "No entries found"

### Closing History

- Tap the **"Close"** button at the bottom of the dialog

---

## Opening the Gate

### Using the Open Gate Button

1. Locate the **red "Open Gate" button** in the top right of the app bar
2. Tap the button
3. The app will send an HTTP request to open the gate
4. A message will appear at the bottom of the screen:
   - **Success**: "Gate opened successfully"
   - **Error**: "Failed to open gate: [error message]"

### Requirements

- The gate URL must be configured in Settings
- Your device must have internet connectivity
- The gate controller must be accessible at the configured URL

---

## Settings

### Accessing Settings

1. Tap the **Settings icon** (gear) in the app bar
2. The Settings dialog will open

### Available Settings

#### Gate URL Configuration

- **Gate URL Field**: Enter the HTTP URL for your gate controller
- Example format: `http://192.168.0.40/relay/0?turn=on&timer=5`
- This field is required

#### Admin Code

- An admin code is required to save or reset settings
- Contact your administrator for the admin code
- The code must be entered before you can modify settings

### Saving Settings

1. Enter the admin code
2. Modify the Gate URL if needed
3. Tap the **"Save"** button
4. Settings will be saved and the dialog will close

### Resetting Settings

1. Enter the admin code
2. Tap the **"Reset"** button
3. The Gate URL will be restored to the default value
4. Tap **"Save"** to apply the reset

### Canceling Changes

- Tap the **"Cancel"** button to close the dialog without saving

---

## Troubleshooting

### App Won't Start

- **Solution**: Restart your device and try again
- Ensure you have sufficient storage space
- Reinstall the app if the problem persists

### Can't Add Guest Entry

- **Check**: All fields must be filled
- **Check**: Person count must be 1 or greater
- **Solution**: Fill in all required fields and try again

### Gate Won't Open

- **Check**: Verify your internet connection
- **Check**: Ensure the Gate URL is correctly configured in Settings
- **Check**: Verify the gate controller is powered on and accessible
- **Solution**: Review the error message for specific details

### Status Won't Change

- **Solution**: Ensure you're tapping the toggle switch, not just the text
- **Solution**: Wait a moment and try again
- **Solution**: Restart the app if the issue persists

### History Not Showing Entries

- **Note**: History shows all entries, not just today's
- **Check**: Ensure entries have been added
- **Solution**: Add a test entry and check history again

### Settings Won't Save

- **Check**: Admin code must be entered correctly
- **Check**: Gate URL field cannot be empty
- **Solution**: Verify admin code and ensure all fields are valid

### Data Not Persisting

- **Note**: The app uses a local database
- **Solution**: Data should persist automatically
- **Solution**: If data is lost, ensure the app has proper storage permissions

---

## Tips and Best Practices

### Daily Usage

- Add guests as they arrive for accurate tracking
- Update status when guests move between locations
- Review history periodically to track patterns

### Data Management

- The app automatically removes entries older than 3 months
- Cleanup runs automatically on the 1st-7th of each month
- No manual cleanup is required

### Status Management

- Use BEACH status when guests are at the beach area
- Use CONDO status when guests are at the condo area
- Toggle status as guests move between locations

### Gate Control

- Test the gate opening feature after configuring settings
- Keep the gate URL updated if your network configuration changes
- Contact support if gate control issues persist

---

## Support

For technical support or questions:

1. Check this manual for common solutions
2. Review the troubleshooting section
3. Contact your system administrator
4. Provide details about any error messages you encounter

---

## Version Information

- **App Version**: 1.0.0+1
- **Platform**: Android
- **Database**: SQLite (local storage)
- **Last Updated**: 2024

---

## Privacy and Data

- All data is stored locally on your device
- No data is transmitted except when opening the gate
- Guest entries are stored securely in the device database
- Settings are stored locally using device preferences

---

**Note**: This manual covers the standard features of the Gate Monitor App. Some features may vary depending on your specific installation or configuration.

