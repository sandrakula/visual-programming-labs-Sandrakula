// IoT Laboratory Measurements API · Evgeniy Sandrakula · SDP-II-241
workspace "lab8-sandrakula-sdp-ii-241-api" {
  acceptance = {ai_terms: true}
  preferences = {
    internal_docs    : false
    track_performance: true
    sql_names        : false
    sql_columns      : true
  }
}
---
// Stores user information and allows the user to authenticate  against
table user {
  auth = true

  schema {
    int id
    timestamp created_at?=now
    text name filters=trim
    email? email filters=trim|lower
    password? password filters=min:8|minAlpha:1|minDigit:1
  
    // The role of the user within their company (e.g., 'admin', 'member').
    enum role? {
      values = ["admin", "member"]
    }
  
    object password_reset? {
      schema {
        password token?
        timestamp? expiration?
        bool used?
      }
    }
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
    {type: "btree|unique", field: [{name: "email", op: "asc"}]}
  ]

  tags = ["xano:quick-start"]
  items = []
}
---
// Stores logs of user activities and events within the application.
table event_log {
  auth = false

  schema {
    int id
    timestamp created_at?=now
  
    // Reference to the user who performed the action.
    int user_id? {
      table = "user"
    }
  
    // A description of the action performed by the user (e.g., 'login', 'created_invoice', 'updated_profile').
    text action? filters=trim
  
    // Additional data related to the event, such as resource IDs, old/new values, or other contextual information.
    json metadata?
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
  ]

  tags = ["xano:quick-start"]
  items = []
}
---
// Table storing IoT devices used in laboratory experiments
table sandrakula_sdp_ii_241_devices {
  auth = false

  schema {
    // Unique device identifier
    int id
  
    // Device name or label
    text name
  
    // Device hardware type categorization
    enum device_type {
      values = ["Microcontroller", "Sensor", "SBC", "Module", "Display"]
    }
  
    // Whether the device is active and operational
    bool is_active
  
    // Timestamp when device was registered
    timestamp created_at?=now
  }

  index = [{type: "primary", field: [{name: "id"}]}]
  items = [
    {
      id         : 1
      name       : "ESP32 DevKit"
      device_type: "Microcontroller"
      is_active  : true
      created_at : 1796029200000
    }
    {
      id         : 2
      name       : "Arduino Uno"
      device_type: "Microcontroller"
      is_active  : true
      created_at : 1796029260000
    }
    {
      id         : 3
      name       : "Raspberry Pi 4"
      device_type: "SBC"
      is_active  : true
      created_at : 1796029320000
    }
    {
      id         : 4
      name       : "DHT22 Sensor"
      device_type: "Sensor"
      is_active  : true
      created_at : 1796029380000
    }
    {
      id         : 5
      name       : "HC-SR04"
      device_type: "Sensor"
      is_active  : true
      created_at : 1796029440000
    }
    {
      id         : 6
      name       : "ESP8266 NodeMCU"
      device_type: "Microcontroller"
      is_active  : true
      created_at : 1796029500000
    }
    {
      id         : 7
      name       : "Relay Module"
      device_type: "Module"
      is_active  : true
      created_at : 1796029560000
    }
    {
      id         : 8
      name       : "OLED Display"
      device_type: "Display"
      is_active  : true
      created_at : 1796029620000
    }
    {
      id         : 9
      name       : "RFID RC522"
      device_type: "Sensor"
      is_active  : true
      created_at : 1796029680000
    }
    {
      id         : 10
      name       : "BMP280"
      device_type: "Sensor"
      is_active  : false
      created_at : 1796029740000
    }
  ]
}
---
// Table storing laboratory sessions linked to devices
table sandrakula_sdp_ii_241_labs {
  auth = false

  schema {
    // Unique laboratory session identifier
    int id
  
    // Laboratory session name
    text name
  
    // Native single Table Reference to Devices
    int device_id {
      table = "sandrakula_sdp_ii_241_devices"
    }
  
    // Planned duration of the lab in minutes
    int duration_minutes
  
    // Operational status of the lab session
    enum status {
      values = ["Planned", "In progress", "Completed"]
    }
  
    // Timestamp when lab was created
    timestamp created_at?=now
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "device_id"}]}
  ]

  items = [
    {
      id              : 1
      name            : "Temperature monitoring"
      device_id       : 4
      duration_minutes: 60
      status          : "Completed"
      created_at      : 1796112000000
    }
    {
      id              : 2
      name            : "Ultrasonic distance measurement"
      device_id       : 5
      duration_minutes: 45
      status          : "Completed"
      created_at      : 1796115600000
    }
    {
      id              : 3
      name            : "ESP32 Wi-Fi connection test"
      device_id       : 1
      duration_minutes: 50
      status          : "Completed"
      created_at      : 1796119200000
    }
    {
      id              : 4
      name            : "Arduino LED control"
      device_id       : 2
      duration_minutes: 40
      status          : "Completed"
      created_at      : 1796122800000
    }
    {
      id              : 5
      name            : "Raspberry Pi sensor gateway"
      device_id       : 3
      duration_minutes: 90
      status          : "In progress"
      created_at      : 1796198400000
    }
    {
      id              : 6
      name            : "RFID access control"
      device_id       : 9
      duration_minutes: 75
      status          : "Completed"
      created_at      : 1796202000000
    }
    {
      id              : 7
      name            : "OLED display output"
      device_id       : 8
      duration_minutes: 50
      status          : "Completed"
      created_at      : 1796205600000
    }
    {
      id              : 8
      name            : "ESP8266 MQTT communication"
      device_id       : 6
      duration_minutes: 75
      status          : "In progress"
      created_at      : 1796209200000
    }
    {
      id              : 9
      name            : "Relay automation"
      device_id       : 7
      duration_minutes: 60
      status          : "Completed"
      created_at      : 1796284800000
    }
    {
      id              : 10
      name            : "Atmospheric pressure measurement"
      device_id       : 10
      duration_minutes: 55
      status          : "Planned"
      created_at      : 1796288400000
    }
  ]
}
---
// Table storing IoT sensor measurements for laboratory sessions
table sandrakula_sdp_ii_241_measurements {
  auth = false

  schema {
    // Unique measurement record identifier
    int id
  
    // Native single Table Reference to Labs
    int lab_id {
      table = "sandrakula_sdp_ii_241_labs"
    }
  
    // Name or label of the measurement
    text name
  
    // Measured numeric value
    decimal value
  
    // Unit of measurement
    text unit
  
    // Validation flag indicating whether measurement reading is valid
    bool is_valid
  
    // Timestamp when measurement was recorded
    timestamp measured_at?=now
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "lab_id"}]}
  ]

  items = [
    {
      id         : 1
      lab_id     : 1
      name       : "Ambient temperature"
      value      : "23.50000"
      unit       : "C"
      is_valid   : true
      measured_at: 1796372100000
    }
    {
      id         : 2
      lab_id     : 2
      name       : "Target distance"
      value      : "42.70000"
      unit       : "cm"
      is_valid   : true
      measured_at: 1796373000000
    }
    {
      id         : 3
      lab_id     : 3
      name       : "Wi-Fi association time"
      value      : "812.40000"
      unit       : "ms"
      is_valid   : true
      measured_at: 1796373900000
    }
    {
      id         : 4
      lab_id     : 4
      name       : "LED forward voltage"
      value      : "1.94000"
      unit       : "V"
      is_valid   : true
      measured_at: 1796374800000
    }
    {
      id         : 5
      lab_id     : 5
      name       : "Gateway ingestion delay"
      value      : "36.80000"
      unit       : "ms"
      is_valid   : true
      measured_at: 1796375700000
    }
    {
      id         : 6
      lab_id     : 6
      name       : "RFID tag read time"
      value      : "53.20000"
      unit       : "ms"
      is_valid   : true
      measured_at: 1796376600000
    }
    {
      id         : 7
      lab_id     : 7
      name       : "OLED refresh time"
      value      : "26.40000"
      unit       : "ms"
      is_valid   : true
      measured_at: 1796377500000
    }
    {
      id         : 8
      lab_id     : 8
      name       : "MQTT round-trip latency"
      value      : "86.30000"
      unit       : "ms"
      is_valid   : true
      measured_at: 1796378400000
    }
    {
      id         : 9
      lab_id     : 9
      name       : "Relay coil voltage"
      value      : "4.96000"
      unit       : "V"
      is_valid   : true
      measured_at: 1796379300000
    }
    {
      id         : 10
      lab_id     : 10
      name       : "Bench pressure reading"
      value      : "1008.46000"
      unit       : "hPa"
      is_valid   : false
      measured_at: 1796380200000
    }
  ]
}
---
// Creates a record in the event log table
function "Quick Start/log_event" {
  input {
    // Unique identifier for the user who performed the action.
    int user_id
  
    // A description of the action performed by the user (e.g., 'login', 'created_invoice').
    text action
  
    // Additional data related to the event, such as resource IDs or old/new values.
    json metadata?
  }

  stack {
    // Add a new user event log entry
    db.add event_log {
      data = {
        created_at: "now"
        user_id   : $input.user_id
        action    : $input.action
        metadata  : $input.metadata
      }
    } as $new_log_entry
  }

  response = null
  tags = ["xano:quick-start"]
}
---
// This function generates a magic token with a 60 minute expiration date.
function "Quick Start/generate_magic_link" {
  input {
    email email?
  }

  stack {
    // Checks that the email input is not empty
    precondition ($input.email != null) {
      error = "email is required but was not suppiled. "
    }
  
    // Gets the user record by email
    db.query user {
      where = $db.user.email == $input.email
      return = {type: "single"}
    } as $user
  
    // Verifies that the user record exists
    precondition ($user != null) {
      error_type = "notfound"
      error = "No user found for that email."
    }
  
    // Creates a unique UUID as token
    security.create_uuid as $token
  
    // Builds the password reset object
    var $password_reset {
      value = {}
        |set:"token":$token
        |set:"expiration":(now
          |add_secs_to_timestamp:(3600|to_int)
        )
        |set:"used":false
    }
  
    // Updates the user record with the password reset object
    db.edit user {
      field_name = "id"
      field_value = $user|get:"id":0
      data = {password_reset: $password_reset}
    } as $updated_password_reset
  }

  response = {token: $token, email: $updated_password_reset.email}
  tags = ["xano:quick-start"]
}
---
// Checks that a user has the appropriate role level. This example sets a hierarchy of roles, and a user must pass the minimum level to execute.
function "Quick Start/enforce_role" {
  input {
    // The ID of the user to check the role for.
    int user_id
  
    // The role required to perform the action.
    text required_role
  }

  stack {
    // Defines a hierarchy of roles with numerical levels.
    var $role_hierarchy {
      value = {admin: 2, member: 1}
    }
  
    // Retrieve the user's role from the database.
    db.get user {
      field_name = "id"
      field_value = $input.user_id
      output = ["role"]
    } as $user
  
    // Ensure the user exists
    precondition ($user != null) {
      error_type = "inputerror"
      error = "User not found with the provided ID."
    }
  
    // Extract the user's role from the retrieved user data.
    var $user_role {
      value = $user.role
    }
  
    // Get the numerical level of the user's role. Defaults to 0 if not defined.
    var $user_role_level {
      value = $role_hierarchy|get:$user_role
    }
  
    // Get the numerical level of the required role. Defaults to 0 if not defined.
    var $required_role_level {
      value = $role_hierarchy|get:$input.required_role
    }
  
    // Ensure the required role is a valid, defined role in the hierarchy.
    precondition ($required_role_level > 0) {
      error_type = "inputerror"
      error = "Invalid required role specified: " ~ $input.required_role
    }
  
    // Check if the user's role level is sufficient for the required role.
    conditional {
      if ($user_role_level < $required_role_level) {
        throw {
          name = "accessdenied"
          value = "User does not have the required role to perform this action. Required: " ~ $input.required_role ~ ", Actual: " ~ $user_role
        }
      }
    }
  }

  response = null
  tags = ["xano:quick-start"]
}
---
// Seeds exactly 10 records per table with preserved IDs and synthetic timestamps
function sandrakula_sdp_ii_241_seed_data {
  input {
  }

  stack {
    // Array of device records to seed
    var $devices {
      value = [
        {id: 1, name: "ESP32 DevKit", device_type: "Microcontroller", is_active: true, created_at: "2026-11-30T09:00:00Z"|to_timestamp}
        {id: 2, name: "Arduino Uno", device_type: "Microcontroller", is_active: true, created_at: "2026-11-30T09:01:00Z"|to_timestamp}
        {id: 3, name: "Raspberry Pi 4", device_type: "SBC", is_active: true, created_at: "2026-11-30T09:02:00Z"|to_timestamp}
        {id: 4, name: "DHT22 Sensor", device_type: "Sensor", is_active: true, created_at: "2026-11-30T09:03:00Z"|to_timestamp}
        {id: 5, name: "HC-SR04", device_type: "Sensor", is_active: true, created_at: "2026-11-30T09:04:00Z"|to_timestamp}
        {id: 6, name: "ESP8266 NodeMCU", device_type: "Microcontroller", is_active: true, created_at: "2026-11-30T09:05:00Z"|to_timestamp}
        {id: 7, name: "Relay Module", device_type: "Module", is_active: true, created_at: "2026-11-30T09:06:00Z"|to_timestamp}
        {id: 8, name: "OLED Display", device_type: "Display", is_active: true, created_at: "2026-11-30T09:07:00Z"|to_timestamp}
        {id: 9, name: "RFID RC522", device_type: "Sensor", is_active: true, created_at: "2026-11-30T09:08:00Z"|to_timestamp}
        {id: 10, name: "BMP280", device_type: "Sensor", is_active: false, created_at: "2026-11-30T09:09:00Z"|to_timestamp}
      ]
    }
  
    // Insert device records if not already present
    foreach ($devices) {
      each as $dev {
        // Check if device already exists
        db.has sandrakula_sdp_ii_241_devices {
          field_name = "id"
          field_value = $dev.id
        } as $dev_exists
      
        // Add device record when missing
        conditional {
          if (!$dev_exists) {
            db.add sandrakula_sdp_ii_241_devices {
              data = {
                name       : $dev.name
                device_type: $dev.device_type
                is_active  : $dev.is_active
                created_at : $dev.created_at
              }
            } as $inserted_dev
          }
        }
      }
    }
  
    // Array of laboratory session records to seed
    var $labs {
      value = [
        {id: 1, name: "Temperature monitoring", device_id: 4, duration_minutes: 60, status: "Completed", created_at: "2026-12-01T08:00:00Z"|to_timestamp}
        {id: 2, name: "Ultrasonic distance measurement", device_id: 5, duration_minutes: 45, status: "Completed", created_at: "2026-12-01T09:00:00Z"|to_timestamp}
        {id: 3, name: "ESP32 Wi-Fi connection test", device_id: 1, duration_minutes: 50, status: "Completed", created_at: "2026-12-01T10:00:00Z"|to_timestamp}
        {id: 4, name: "Arduino LED control", device_id: 2, duration_minutes: 40, status: "Completed", created_at: "2026-12-01T11:00:00Z"|to_timestamp}
        {id: 5, name: "Raspberry Pi sensor gateway", device_id: 3, duration_minutes: 90, status: "In progress", created_at: "2026-12-02T08:00:00Z"|to_timestamp}
        {id: 6, name: "RFID access control", device_id: 9, duration_minutes: 75, status: "Completed", created_at: "2026-12-02T09:00:00Z"|to_timestamp}
        {id: 7, name: "OLED display output", device_id: 8, duration_minutes: 50, status: "Completed", created_at: "2026-12-02T10:00:00Z"|to_timestamp}
        {id: 8, name: "ESP8266 MQTT communication", device_id: 6, duration_minutes: 75, status: "In progress", created_at: "2026-12-02T11:00:00Z"|to_timestamp}
        {id: 9, name: "Relay automation", device_id: 7, duration_minutes: 60, status: "Completed", created_at: "2026-12-03T08:00:00Z"|to_timestamp}
        {id: 10, name: "Atmospheric pressure measurement", device_id: 10, duration_minutes: 55, status: "Planned", created_at: "2026-12-03T09:00:00Z"|to_timestamp}
      ]
    }
  
    // Insert lab records if not already present
    foreach ($labs) {
      each as $lab {
        // Check if lab session already exists
        db.has sandrakula_sdp_ii_241_labs {
          field_name = "id"
          field_value = $lab.id
        } as $lab_exists
      
        // Add lab record when missing
        conditional {
          if (!$lab_exists) {
            db.add sandrakula_sdp_ii_241_labs {
              data = {
                name            : $lab.name
                device_id       : $lab.device_id
                duration_minutes: $lab.duration_minutes
                status          : $lab.status
                created_at      : $lab.created_at
              }
            } as $inserted_lab
          }
        }
      }
    }
  
    // Array of measurement records to seed
    var $measurements {
      value = [
        {id: 1, lab_id: 1, name: "Ambient temperature", value: 23.5, unit: "C", is_valid: true, measured_at: "2026-12-04T08:15:00Z"|to_timestamp}
        {id: 2, lab_id: 2, name: "Target distance", value: 42.7, unit: "cm", is_valid: true, measured_at: "2026-12-04T08:30:00Z"|to_timestamp}
        {id: 3, lab_id: 3, name: "Wi-Fi association time", value: 812.4, unit: "ms", is_valid: true, measured_at: "2026-12-04T08:45:00Z"|to_timestamp}
        {id: 4, lab_id: 4, name: "LED forward voltage", value: 1.94, unit: "V", is_valid: true, measured_at: "2026-12-04T09:00:00Z"|to_timestamp}
        {id: 5, lab_id: 5, name: "Gateway ingestion delay", value: 36.8, unit: "ms", is_valid: true, measured_at: "2026-12-04T09:15:00Z"|to_timestamp}
        {id: 6, lab_id: 6, name: "RFID tag read time", value: 53.2, unit: "ms", is_valid: true, measured_at: "2026-12-04T09:30:00Z"|to_timestamp}
        {id: 7, lab_id: 7, name: "OLED refresh time", value: 26.4, unit: "ms", is_valid: true, measured_at: "2026-12-04T09:45:00Z"|to_timestamp}
        {id: 8, lab_id: 8, name: "MQTT round-trip latency", value: 86.3, unit: "ms", is_valid: true, measured_at: "2026-12-04T10:00:00Z"|to_timestamp}
        {id: 9, lab_id: 9, name: "Relay coil voltage", value: 4.96, unit: "V", is_valid: true, measured_at: "2026-12-04T10:15:00Z"|to_timestamp}
        {id: 10, lab_id: 10, name: "Bench pressure reading", value: 1008.46, unit: "hPa", is_valid: false, measured_at: "2026-12-04T10:30:00Z"|to_timestamp}
      ]
    }
  
    // Insert measurement records if not already present
    foreach ($measurements) {
      each as $m {
        // Check if measurement already exists
        db.has sandrakula_sdp_ii_241_measurements {
          field_name = "id"
          field_value = $m.id
        } as $m_exists
      
        // Add measurement record when missing
        conditional {
          if (!$m_exists) {
            db.add sandrakula_sdp_ii_241_measurements {
              data = {
                lab_id     : $m.lab_id
                name       : $m.name
                value      : $m.value
                unit       : $m.unit
                is_valid   : $m.is_valid
                measured_at: $m.measured_at
              }
            } as $inserted_m
          }
        }
      }
    }
  }

  response = {
    devices_seeded     : 10
    labs_seeded        : 10
    measurements_seeded: 10
    message            : "Seed data successfully populated"
  }
}
---
// This group provides endpoints for user login, signup, and reset password, returning authentication tokens and user records.
api_group Authentication {
  canonical = "zLLJjx8-"
  swagger = {active: false}
  tags = ["xano:quick-start"]
}
---
// Contains API Endpoints for reports of event logs
api_group "Event Logs" {
  canonical = "RPs1cvze"
  swagger = {active: false}
  tags = ["xano:quick-start"]
}
---
// Sandrakula SDP-II-241 — IoT API
api_group "Sandrakula SDP-II-241 — IoT API" {
  canonical = "sandrakula-sdp-ii-241-iot-api"
}
---
// Login and retrieve an authentication token
query "auth/login" verb=POST {
  api_group = "Authentication"

  input {
    email email? filters=trim|lower
    text password?
  }

  stack {
    // Get the user record via email
    db.get user {
      field_name = "email"
      field_value = $input.email
      output = ["id", "created_at", "name", "email", "password", "role"]
    } as $user
  
    // Check to make sure a user with that email exists
    precondition ($user != null) {
      error_type = "accessdenied"
      error = "Invalid Credentials."
    }
  
    // Check that the password matches the hashed password
    security.check_password {
      text_password = $input.password
      hash_password = $user.password
    } as $pass_result
  
    // Verify that the password check passed
    precondition ($pass_result) {
      error_type = "accessdenied"
      error = "Invalid Credentials."
    }
  
    // Create an authentication token
    security.create_auth_token {
      table = "user"
      extras = {}
      expiration = 86400
      id = $user.id
    } as $authToken
  
    // Create an event log for login
    function.run "Quick Start/log_event" {
      input = {user_id: $user.id, action: "login", metadata: $user}
    } as $event_log
  }

  response = {authToken: $authToken, user_id: $user.id}
  tags = ["xano:quick-start"]
}
---
// Get the user record belonging to the authentication token
query "auth/me" verb=GET {
  api_group = "Authentication"
  auth = "user"

  input {
  }

  stack {
    // Get the user record based on the auth ID
    db.get user {
      field_name = "id"
      field_value = $auth.id
      output = ["id", "created_at", "name", "email", "role"]
    } as $user
  
    // Create an event log for get user record
    function.run "Quick Start/log_event" {
      input = {
        user_id : $user.id
        action  : "get_auth_user"
        metadata: $user
      }
    } as $event_log
  }

  response = $user
  tags = ["xano:quick-start"]
}
---
// Signup and retrieve an authentication token
query "auth/signup" verb=POST {
  api_group = "Authentication"

  input {
    text name?
    email email? filters=trim|lower
    text password?
  }

  stack {
    // Check if a user record with that email exists
    db.get user {
      field_name = "email"
      field_value = $input.email
    } as $user
  
    // Verify that the email being used to sign up is unique
    precondition ($user == null) {
      error_type = "accessdenied"
      error = "An account with this email already exists."
    }
  
    // Create a new user record
    db.add user {
      data = {
        created_at: "now"
        name      : $input.name
        email     : $input.email
        password  : $input.password
        role      : "member"
      }
    } as $user
  
    // Create an authentiction token
    security.create_auth_token {
      table = "user"
      extras = {}
      expiration = 86400
      id = $user.id
    } as $authToken
  
    // Create an event log for signup
    function.run "Quick Start/log_event" {
      input = {user_id: $user.id, action: "signup", metadata: $user}
    } as $event_log
  }

  response = {authToken: $authToken, user_id: $user.id}
  tags = ["xano:quick-start"]
}
---
// Pull all event logs for the authenticated user
query "logs/user/my_events" verb=GET {
  api_group = "Event Logs"
  auth = "user"

  input {
  }

  stack {
    // Retrieve event logs for the authenticated user
    db.query event_log {
      where = $db.event_log.user_id == $auth.id
      return = {type: "list"}
    } as $user_events
  }

  response = $user_events
  tags = ["xano:quick-start"]
}
---
// Get collection of measurements with optional lab filtering, sorting, and pagination
query measurements verb=GET {
  api_group = "Sandrakula SDP-II-241 — IoT API"

  input {
    // Optional filter by laboratory session ID
    int lab_id?
  
    // Page number for pagination
    int page?=1 filters=min:1
  
    // Number of records per page
    int per_page?=5 filters=min:1|max:100
  
    // Sort direction by record id
    enum sort?=asc {
      values = ["asc", "desc"]
    }
  }

  stack {
    // Execute query with sorting, optional filtering, and total metadata
    conditional {
      if ($input.sort == "desc") {
        db.query sandrakula_sdp_ii_241_measurements {
          where = $db.sandrakula_sdp_ii_241_measurements.lab_id ==? $input.lab_id
          sort = {id: "desc"}
          return = {
            type  : "list"
            paging: {
              page    : $input.page
              per_page: $input.per_page
              totals  : true
            }
          }
        } as $measurements
      }
    
      else {
        db.query sandrakula_sdp_ii_241_measurements {
          where = $db.sandrakula_sdp_ii_241_measurements.lab_id ==? $input.lab_id
          sort = {id: "asc"}
          return = {
            type  : "list"
            paging: {
              page    : $input.page
              per_page: $input.per_page
              totals  : true
            }
          }
        } as $measurements
      }
    }
  }

  response = $measurements
}
---
// Create a new measurement record
query measurements verb=POST {
  api_group = "Sandrakula SDP-II-241 — IoT API"

  input {
    // Reference to existing laboratory session
    int lab_id
  
    // Measurement name or metric description
    text name filters=trim
  
    // Measured numeric value
    decimal value
  
    // Measurement unit
    text unit filters=trim
  
    // Validity status of reading
    bool is_valid
  
    // Timestamp when measurement was recorded
    timestamp measured_at
  }

  stack {
    // Validate measurement name is not empty
    precondition (($input.name|strlen) > 0) {
      error_type = "inputerror"
      error = "Measurement name cannot be blank"
    }
  
    // Validate measurement unit is not empty
    precondition (($input.unit|strlen) > 0) {
      error_type = "inputerror"
      error = "Measurement unit cannot be blank"
    }
  
    // Check lab existence before inserting
    db.has sandrakula_sdp_ii_241_labs {
      field_name = "id"
      field_value = $input.lab_id
    } as $lab_exists
  
    // Enforce that referenced lab exists
    precondition ($lab_exists) {
      error_type = "notfound"
      error = "Referenced lab does not exist"
    }
  
    // Add new measurement record
    db.add sandrakula_sdp_ii_241_measurements {
      data = {
        lab_id     : $input.lab_id
        name       : $input.name
        value      : $input.value
        unit       : $input.unit
        is_valid   : $input.is_valid
        measured_at: $input.measured_at
      }
    } as $new_measurement
  }

  response = $new_measurement
}
---
// Delete a measurement by ID
query "measurements/{id}" verb=DELETE {
  api_group = "Sandrakula SDP-II-241 — IoT API"

  input {
    // Unique identifier of the measurement to delete
    int id
  }

  stack {
    // Retrieve existing measurement record
    db.get sandrakula_sdp_ii_241_measurements {
      field_name = "id"
      field_value = $input.id
    } as $measurement
  
    // Precondition check that measurement exists
    precondition ($measurement != null) {
      error_type = "notfound"
      error = "Measurement not found"
    }
  
    // Delete measurement record from database
    db.del sandrakula_sdp_ii_241_measurements {
      field_name = "id"
      field_value = $input.id
    }
  }

  response = {
    message: "Measurement deleted successfully"
    success: true
  }
}
---
// Get a single measurement by ID
query "measurements/{id}" verb=GET {
  api_group = "Sandrakula SDP-II-241 — IoT API"

  input {
    // Unique identifier of the measurement
    int id
  }

  stack {
    // Retrieve measurement record by id
    db.get sandrakula_sdp_ii_241_measurements {
      field_name = "id"
      field_value = $input.id
    } as $measurement
  
    // Precondition check that measurement exists
    precondition ($measurement != null) {
      error_type = "notfound"
      error = "Measurement not found"
    }
  }

  response = $measurement
}
---
// Update an existing measurement partially
query "measurements/{id}" verb=PATCH {
  api_group = "Sandrakula SDP-II-241 — IoT API"

  input {
    // Unique identifier of the measurement to update
    int id
  
    // Reference to existing laboratory session
    int? lab_id?
  
    // Measurement name or metric description
    text? name? filters=trim
  
    // Measured numeric value
    decimal? value?
  
    // Measurement unit
    text? unit? filters=trim
  
    // Validity status of reading
    bool? is_valid?
  
    // Timestamp when measurement was recorded
    timestamp? measured_at?
  }

  stack {
    // Retrieve the existing measurement record
    db.get sandrakula_sdp_ii_241_measurements {
      field_name = "id"
      field_value = $input.id
    } as $measurement
  
    // Precondition check that measurement exists
    precondition ($measurement != null) {
      error_type = "notfound"
      error = "Measurement not found"
    }
  
    // Validate textual name if provided
    conditional {
      if ($input.name !== null) {
        precondition (($input.name|strlen) > 0) {
          error_type = "inputerror"
          error = "Measurement name cannot be blank"
        }
      }
    }
  
    // Validate textual unit if provided
    conditional {
      if ($input.unit !== null) {
        precondition (($input.unit|strlen) > 0) {
          error_type = "inputerror"
          error = "Measurement unit cannot be blank"
        }
      }
    }
  
    // Validate changed lab reference if provided
    conditional {
      if ($input.lab_id !== null) {
        // Check lab existence
        db.has sandrakula_sdp_ii_241_labs {
          field_name = "id"
          field_value = $input.lab_id
        } as $lab_exists
      
        // Enforce that referenced lab exists
        precondition ($lab_exists) {
          error_type = "notfound"
          error = "Referenced lab does not exist"
        }
      }
    }
  
    // Apply only supplied values, retaining valid zero and false.
    db.patch sandrakula_sdp_ii_241_measurements {
      field_name = "id"
      field_value = $input.id
      data = {}
        |set_ifnotnull:"lab_id":$input.lab_id
        |set_ifnotnull:"name":$input.name
        |set_ifnotnull:"value":$input.value
        |set_ifnotnull:"unit":$input.unit
        |set_ifnotnull:"is_valid":$input.is_valid
        |set_ifnotnull:"measured_at":$input.measured_at
    } as $updated_measurement
  }

  response = $updated_measurement
}
---
// Use this endpoint to send a welcome email to a user
query "message/send_welcome_email" verb=POST {
  api_group = "Authentication"

  input {
    // The ID of the user to send the welcome email to.
    int user_id
  }

  stack {
    // Retrieve the user record for the given user ID.
    db.get user {
      field_name = "id"
      field_value = $input.user_id
    } as $user_record
  
    // Ensure the user record exists before proceeding.
    precondition ($user_record != null) {
      error_type = "notfound"
      error = "User not found."
    }
  
    // Set the subject line for the welcome email.
    var $email_subject {
      value = "Welcome to Our Service, " ~ $user_record.name ~ "!"
    }
  
    // Construct the HTML body of the welcome email.
    var $email_body {
      value = "<html><body><h1>Welcome, " ~ $user_record.name ~ "!</h1><p>Thank you for joining our service. We're excited to have you!</p><p>Best regards,<br>The Team</p></body></html>"
    }
  
    // Send welcome email
    util.send_email {
      service_provider = "xano"
      subject = $email_subject
      message = $email_body
    } as $send_email
  
    // Log welcome email sent for user
    function.run "Quick Start/log_event" {
      input = {
        user_id : $input.user_id
        action  : "welcome_email_sent"
        metadata: {}
      }
    } as $event_log
  }

  response = $send_email
  tags = ["xano:quick-start"]
}
---
// Exchanges magic token for auth token. Logs in user with the one-time link.
query "reset/magic-link-login" verb=POST {
  api_group = "Authentication"

  input {
    text magic_token? filters=trim
    text email? filters=trim
  }

  stack {
    // Check to make sure the magic token exists
    precondition ($input.magic_token != null) {
      error = "magic_token is required but was not provided."
    }
  
    // Check to make sure the email exists
    precondition ($input.email != null) {
      error = "email is required but not provided"
    }
  
    // Get the user record with the email from the URL
    db.get user {
      field_name = "email"
      field_value = $input.email
      output = [
        "id"
        "created_at"
        "name"
        "email"
        "role"
        "password_reset.token"
        "password_reset.expiration"
        "password_reset.used"
      ]
    } as $user
  
    // Validate the UUID matches the hashed value
    security.check_password {
      text_password = $input.magic_token
      hash_password = $user.password_reset.token
    } as $verify_token
  
    // Verify the UUID validation is true
    precondition ($verify_token) {
      error_type = "unauthorized"
      error = "The token did not match"
    }
  
    // Check that the password reset token has not expired
    precondition ($user.password_reset.expiration > now) {
      error = "Magic token has expired. Please request another one."
    }
  
    // Check to make sure the password reset has not been used
    precondition ($user.password_reset.used == false) {
      error = "This magic link has already been used. Please request another one."
    }
  
    // Create an authentication token
    security.create_auth_token {
      table = "user"
      extras = ""
      expiration = 86400
      id = $user.id
    } as $auth_token
  
    // Update the user record that the password reset token has been used
    db.edit user {
      field_name = "id"
      field_value = $user.id
      data = {
        password_reset: {
        token     : $user.password_reset.token
        expiration: $user.password_reset.expiration
        used      : true
      }
      }
    } as $user1
  
    // Create an event log for password reset login
    function.run "Quick Start/log_event" {
      input = {
        user_id : $user.id
        action  : "login_for_password_reset"
        metadata: $user1
      }
    } as $event_log
  }

  response = {authToken: $auth_token, user_id: $user1.id}
  tags = ["xano:quick-start"]
}
---
// Request a one-time magic link to reset password
query "reset/request-reset-link" verb=GET {
  api_group = "Authentication"

  input {
    email email?
  }

  stack {
    // Generate a one-time magic link
    function.run "Quick Start/generate_magic_link" {
      input = {email: $input.email}
    } as $token_and_email
  
    // Check that the link exists
    precondition ($token_and_email != null) {
      error = "Magic link could not be created. Try again."
    }
  
    // Create a variable with the API base URL
    var $api_base_url {
      value = $env.$api_baseurl
    }
  
    // Create magic link
    var $magic_link {
      value = $api_base_url
        |concat:"1_start_here_demo_page#/update-password":"/"
        |concat:$token_and_email.token:"?magic_token="
        |concat:$token_and_email.email:""
    }
  
    // Create HTML message to include magic reset password link
    util.template_engine {
      value = """
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <title>Password Reset</title>
        </head>
        <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
          <div style="max-width: 600px; margin: 20px auto; padding: 20px; border: 1px solid #ddd; border-radius: 5px;">
            <h2>Password Reset Request</h2>
            <p>Hello,</p>
            <p>We received a request to reset your password. To proceed, please click the link below:</p>
            <p style="text-align: center; margin: 30px 0;">
              <a href="{{ $var.magic_link }}" style="display: inline-block; padding: 12px 25px; background-color: #007bff; color: #ffffff; text-decoration: none; border-radius: 4px; font-size: 16px;">
                Reset Your Password
              </a>
            </p>
            <p>If you did not request a password reset, please ignore this email.</p>
            <p>Thank you.</p>
          </div>
        </body>
        </html>
        """
    } as $message
  
    // Send email with password reset link
    util.send_email {
      service_provider = "xano"
      subject = "Your password reset request"
      message = $message
    } as $send_email
  }

  response = {
    message: {}|set:"success":true|set:"message":"magic link sent"
  }

  tags = ["xano:quick-start"]
}
---
// Allows user to update the password in the password reset flow
query "reset/update_password" verb=POST {
  api_group = "Authentication"
  auth = "user"

  input {
    text password? filters=trim|min:8
    text confirm_password? filters=trim
  }

  stack {
    // Check that the password inputs are matching
    precondition ($input.password == $input.confirm_password) {
      error = "Passwords do not match!"
    }
  
    // Get user record based on the id of the auth token
    db.get user {
      field_name = "id"
      field_value = $auth.id
    } as $user
  
    // Check that the user record id matches the auth id
    precondition ($user.id == $auth.id) {
      error_type = "accessdenied"
    }
  
    // Update user record with the new password
    db.edit user {
      field_name = "id"
      field_value = $auth.id
      data = {password: $input.password}
    } as $user
  
    // Create event log
    function.run "Quick Start/log_event" {
      input = {
        user_id : $user.id
        action  : "reset_password"
        metadata: $user
      }
    } as $event_log
  }

  response = {
    message: {"success":"true","message":"Password updated"}
  }

  tags = ["xano:quick-start"]
}
---
addon user {
  input {
    int user_id? {
      table = "user"
    }
  }

  stack {
    db.query user {
      where = $db.user.id == $input.user_id
      return = {type: "single"}
    }
  }
}