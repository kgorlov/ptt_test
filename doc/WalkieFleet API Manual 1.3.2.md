

# WalkieFleet Server API Manual

Overview

WalkieFleet Server API allows developing third-part applications interfacing with WalkieFleet server. API allows connection for both client and dispatcher operation.

All data exchange between application and server is established over WebSocket protocol. Data messages exchanged between application and server are encoded in JSON format.

Prerequisites

* Third-Party Connection license must be applied on server to enable connection to server over WebSocket protocol

* WebSocket port should be specified in network settings to accept client connections (See Server Manager / Network Settings Window).

* WebSocket port should be specified in server startup configuration to accept dispatcher connections (Server Manager / Server Startup Configuration Window).

Protocol Definition for Client Connection

# Login Routine

## **Message “SERVER\_CONFIG”**

Comes from server to client right upon successful connection to WebSocket port specified in Network Settings.

| Parameter | Type | Value |
| :---- | :---- | :---- |

| MessageID | String | “SERVER\_CONFIG” |
| :---- | :---: | :---- |
| VoipPort | Int | Voice UDP port on server. Voice RTP data is sent to this port along PTT call |
| VideoPort | Int | Video UDP port on server. Video RTP data is sent to this port along PTT call |
| AudioSampleRate | Int | Audio sample rate is required for appropriate voice processing for PTT calls |
| FrameSize | Int | Frame size is required for appropriate voice processing for PTT calls |
| Example: { "MessageID": "SERVER\_CONFIG", "VoipPort": 10000, "VideoPort": 10001, "AudioSampleRate": 16000, "AudioFrameSize": 60, } |  |  |

## **Message “DEVICE\_CONFIG”**

Must be sent from client to server in response to “SERVER\_CONFIG” message.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “DEVICE\_CONFIG” |
| Ssrc | UInt32 | Random number required for RTP transmissions. Must be unique for every client connected to the system. |
| AppName | String | Application name |
| VersionCode | Int | Version code. Recommended to increment it by 1 with every new application release |
| VersionName | String | Application version. Major number must be the same as Major number of the server version. Otherwise server will refuse the connection. |
| Password | String | Password to connect to the server (Login name is specified in DeviceData section) |
| AudioCodec | Int | Codec used to encode voice PCM 1 \= ALAW, 2 \= ULAW |
| DeviceData | Object |  |
|  DeviceData properties |  |  |

| SessionID | String | Random Guid encoded to Base64. New SessionID must be generated at every connection to server. |
| :---- | :---: | :---- |
| ID | String | Device ID. Guid encoded to Base64 Device ID should be unique in scope of all other devices working in the system, but it shouldn’t change for the same device. It is recommended to generate it once and persist on device storage for further usage. |
| StatusID | String | ID of status selected on the device. Statuses are defined in WalkieFleet network settings. List of available statuses are delivered to client in DATAEX message described below. |
| Login | String | Login name |
| AvatarHash | String | Hash value of device avatar. Empty string in case of no avatar. See more details in “User Avatar Control” section. |
| DeviceDescription | String | String describing the device. Consist of 4 mandatory properties: MANUFACTURER, MODEL, SERIAL, OSVERSION All properties must present in the string, but values can be any (See example below) |
| Example: { "MessageID": “DEVICE\_CONFIG”, "Ssrc": 103843, "VersionCode": 1, "VersionName": “5.5.5”, "AudioCodec": 1, "Password": "", "DeviceData":{ "SessionID":"eAcAJ93VmUKNS1B91Zr/kw==", "ID":" ZIUTCdKbrUW+/f5K/H7iNg==", "StatusID":"AAAAAAAAAAAAAAAAAAAAAA==", "Login":"demo1", "DeviceDescription":"MANUFACTURER=MYCOMPANY;MODEL=MYDEVICE;SERIAL=12345;OSV ERSION=5.5" } } |  |  |

## **Message “CONFIG\_SERVER\_RESPONSE\_ACK”**

Comes from server to client in response to “DEVICE\_CONFIG” message in case when server allows client to send login request.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “CONFIG\_SERVER\_RESPONSE\_ACK” |
| Welcome | String | Welcome message |
| AllowedOps | Int | Defines permissions assigned to user in network settings. |
| Example: { "MessageID": "CONFIG\_SERVER\_RESPONSE\_ACK", "Welcome": "Welcome to Fleet Server v 5.5.3", "AllowedOps": 33423826 } |  |  |

## **Message “CONFIG\_SERVER\_RESPONSE\_NACK”**

Comes from server to client in response to “DEVICE\_CONFIG” message in case when server denies client to connect.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “CONFIG\_SERVER\_RESPONSE\_NACK” |
| MinVersionName | String | Minimal client version required to connect |
| Reason | String | Text message explaining reason to deny the connection |
| ResponseCode | Int | 1 \= Invalid client version 2 \= Invalid user name or password 3 \= Exceeded number of available user connections 4 \= Multiple logins are prohibited for this user and another device is already connected with these credentials |
| Example: { "MessageID": "CONFIG\_SERVER\_RESPONSE\_NACK", "ResponseCode": 2, "MinVersionName": "5.0" "Reason": "Invalid name or password." } |  |  |

## **Message “LOGIN”**

Must be sent from client to server in response to “CONFIG\_SERVER\_RESPONSE\_ACK” message.

| Parameter | Type | Value |
| :---- | :---- | :---- |

| MessageID | String | “LOGIN” |
| :---- | :---- | :---- |
| Example: { "MessageID": "LOGIN" } |  |  |

## **Message “LOGIN\_RESPONSE”**

Comes from server to client in response to “LOGIN” message.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “LOGIN\_RESPONSE” |
| Response | Int | 0 \= Successful login 1 \= Invalid client version 2 \= Invalid user name or password 3 \= License is expired 4 \= Exceeded number of available user connections 5 \= Server working in demo mode must be restarted 6 \= Multiple logins are prohibited for this user and another device is already connected with these credentials |
| UserID | String | User ID. Guid encoded to Base64. |
| Example: { "MessageID": "LOGIN\_RESPONSE", "Response": 0, "UserID": "jHop3VeEH0OKJ9eLY5V2Pg==" } |  |  |

## **Message “DEVICE\_CONTEXT”**

Comes from server to client in case of successful login.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “DEVICE\_CONTEXT” |
| VideoResolution | Int | 1 \= 320x240 2 \= 640x480 |
| PingTimeout | Int | Keep Alive time (ms) defined on server. Server sends message “PING” at the interval defined in PingTimeout. In case when “PING” doesn’t arrive after PingTImeout, client application should force disconnection and connect to server again. |
| NetworkName | String | Name of connected network |

| NetworkGlobalID | String | Network ID, Guid encoded to Base64. Same for both master and backup servers. |
| :---- | :---: | :---- |
| NetworkInstanceID | String | Network ID, Guid encoded to Base64. Different on master and backup servers. |
| Example: { "MessageID": "DEVICE\_CONTEXT", "VideoResolution": 2, "PingTimeout": 30000, "NetworkName": "WF NETWORK 1", "NetworkGlobalID": "xj+OSSGrz0e95yoQmDSaOw==", "NetworkInstanceID": "SQaJCFjITU2yGZDOVo8DWw==" } |  |  |

# Meta Data (Getting User, Device, Group, Status information)

All information regarding groups, users, devices and statuses available for the client in the network is

delivered through “DATAX” message.

## **“DATAX” message data types (DataType property)**

10 \= Devices. “DATAX” message contains collection of online devices.

11 \= Users. “DATAX” message contains collection of users.

12 \= Groups. “DATAX” message contains collection of groups.

13 \= Statuses. “DATAX” message contains collection of user statuses.

## **“DATAX” message operations (Operation property)**

0 \= Initialize. “DATAX” message coming to client right after successful login to the server.

1 \= Add. “DATAX” message contains new objects added along ongoing session.

2 \= Remove. “DATAX” message contains information about deleted objects. For Devices collection, Remove operation comes when a device goes offline.

3\. \= Change. “DATAX” message contains objects amended along ongoing session.

**Message “DATAEX”**

| Parameter | Type | Value |
| :---- | ----- | :---- |
| MessageID | String | “DATAEX” |
| DataType | Int | Data type (described above) |
| DataObjects | Object Array | See object definitions below |
| **Device Object** |  |  |
| ID | String | Device ID. Guid encoded to Base64. |
| Type | Int | \- mobile client \- console |

| UserID | String | User ID, ID of user account used on the device to login to server. Guid encoded to Base64. |
| :---- | :---: | :---- |
| StatusID | String | ID of status assigned on the device. Guid encoded to Base64. |
| Login | String | Login name used to login to server |
| UserName | String | User name |
| DeviceDescription | String | Device description |
| AvatarHash | String | Hash of the avatar image assigned in native WalkieFleet client application |
| VersionName | String | Application version |
| Example: { "MessageID": "DATAEX", "DataType": 10, "Operation": 0, "DataObjects": \[{ "ID": "aTqoCHxVp1sUhl4YrlbTEw==", "Type": 0, "UserID": "ZIUTCdKbrUW+/f5K/H7iNg==", "StatusID": "AAAAAAAAAAAAAAAAAAAAAA==", "Login": "john", "UserName": "John Smith", "DeviceDescription": "MANUFACTURER=samsung; MODEL=SM-G950F; SERIAL=ce031713e263d4dd0c; OSVERSION=9", "AvatarHash": "", "VersionName": "5.5.3" }\] } |  |  |
| **User Object** |  |  |
| ID | String | User ID. Guid encoded to Base64. |
| Login | String | Login name |
| Name | String | User name |
| Example: { "MessageID": "DATAEX", "DataType": 11, "Operation": 0, "DataObjetcs": \[ { "ID": "eAwlCs34k0OfnQOkQ2pJ8g==", |  |  |

| "Login": "john", "Name": "John Smith" }\] } |  |  |
| :---- | :---: | :---- |
| **Group Object** |  |  |
| ID | String | Group ID. Guid encoded to Base64. |
| Name | String | Group name |
| Priority | Int | Group priority |
| Emergency | Int | 1 – Emergency group |
| AllCall | Int | 1 – All Call group |
| Broadcast | Int | 1 – Broadcast group |
| Example: { "MessageID": "DATAEX", "DataType": 12, "Operation": 0, "DataObjetcs": \[ { "ID": "dgD+pymBhUmhRg62sD9pHQ==", "Name": "GROUP 1", "Priority": 0, "Emergency": 0, "AllCall": 0, "Broadcast": 0 }\] } |  |  |
| **Status Object** |  |  |
| ID | String | Status ID. Guid encoded to Base64. |
| Name | String | Status name |
| Color | Int | Status color (0x0AARRGGBB) |
| Example: { "MessageID": "DATAEX", "DataType": 13, "Operation": 0, "DataObjects": \[ { "ID": "XRSGsB1IYUOQenS3tsaY2w==", "Name": "FREE", |  |  |

# PTT Call Routine

Set of messages for PTT voice and video, group and private calls.

## **Message “PTT\_REQUEST”**

Sent from client to server to start or stop PTT call.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “PTT\_REQUEST” |
| Destination | String | Group ID for group call or Device ID for private call. Guid encoded to Base64. |
| Type | Int | 0 \= Start private voice call 1 \= Stop private voice call 2 \= Start group voice call 3 \= Stop group voice call 4 \= Start private video call 5 \= Stop private video call 6 \= Start group video call 7 \= Stop group video call |
| Example: { "MessageID": "PTT\_REQUEST", |  |  |

## **Message “PTT\_RESPONSE”**

Sent from server to client in response to “PTT\_REQUEST” message. In most of the cases

“PTT\_RESPONSE” is generated by server, but in case of private call, receiving party must send

“PTT\_RESPONSE” message upon receival of “PTT\_CONTROL” message (BEGIN stage of voice or video private call).

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “PTT\_RESPONSE” |
| Destination | String | Group ID for group call or Device ID for private call. Guid encoded to Base64. |
| Type | Int | 0 \= private voice call 2 \= group voice call 4 \=private video call 6 \= group video call |
| Response | Int | 0 \= OK (Ok to proceed with the call, expect PTT\_CONTROL messages) 1 \= Busy (Client can’t make a call to destination device or group) |
| Example: { "MessageID": "PTT\_RESPONSE", "Type": 2, "Destination": "eAcAJ93VmUKNS1B91Zr/kw==", "Response": 0 } |  |  |

## **Message “PTT\_CONTROL”**

Sent from server to client signalizing different stages of PTT call.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “PTT\_CONTROL” |
| Control | Int | 0 (VOICE\_PRIVATE\_BEGIN) \= Private voice call initiated by SourceID 9 (VOICE\_PRIVATE\_ENTER) \= Client enters active call (see notes below) 1 (VOICE\_PRIVATE\_PRESSED) \= SourceID start sending voice RTP data 2 (VOICE\_PRIVATE\_RELEASED) \= SourceID stops sending voice RTP data. Parties participating in the call can respond along private call hangtime defined in server settings. |

|  |  | 3 (VOICE\_PRIVATE\_END) \= Private voice call ended 4 (VOICE\_GROUP\_BEGIN) \= Group voice call initiated by SourceID 10 (VOICE\_GROUP\_ENTER) \= Client enters active call (see notes below) 5 (VOICE\_GROUP\_PRESSED) \= SourceID start sending voice RTP data 6 (VOICE\_GROUP\_RELEASED) \= SourceID stops sending voice RTP data. Parties participating in the call can respond along group call hangtime defined in server settings. 7 (VOICE\_GROUP\_END) \= Group voice call ended 11 (VIDEO\_PRIVATE\_BEGIN) 20 (VIDEO\_PRIVATE\_ENTER) 12 (VIDEO\_PRIVATE\_PRESSED) 13 (VIDEO\_PRIVATE\_RELEASED) 14 (VIDEO\_PRIVATE\_END) 15 (VIDEO\_GROUP\_BEGIN) 21 (VIDEO\_GROUP\_ENTER) 16 (VIDEO\_GROUP\_PRESSED) 17 (VIDEO\_GROUP\_RELEASED) 18 (VIDEO\_GROUP\_END) |
| :---- | ----- | :---- |
| SourceID | String | Device ID initiating a call or currently doing transmission. Guid encoded to Base64. |
| SourceUserID | String | User ID logged in on the device initiating a call or currently doing transmission. Guid encoded to Base64. |
| SourceName | String | User name corresponding to SourceUserID |
| TargetID | String | Group ID for group call or Device ID receiving private call. Guid encoded to Base64. |
| TargetName | String | Group name or user name corresponding to TargetID |
| CallID | String | ID of the call. Valid in scope of the call lifetime. |
| Note\! Client can participate only in one active call, but same time receive signaling information about other group calls designated to the client. ENTER call stage coming in PTT\_CONTROL message signalizes the call is now active for the client. |  |  |
| Example: { "MessageID": "PTT\_CONTROL", "SourceID": "CBSixO/xAEiTGreRtQ1BdA==", "SourceUserID": "Sqr9gJEb8k+vQ7qstNa+Tw==", "SourceName": "Demo1", "TargetID": "eAcAJ93VmUKNS1B91Zr/kw==", "TargetName": "GROUP 2", "CallID": "ddW7HobvJ0+PkD1Y+by+jQ==" "Control": 4 } |  |  |

# Location Tracking

Set of messages to request location data from users or groups and respond to location requests.

## **Message “GPS\_DEVICE\_REQUEST”**

Sent from client to server to request location from certain online devices, users or groups.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “GPS\_DEVICE\_REQUEST” |
| RequestID | String | Unique ID generated for each location request. Guid encoded to Base64. |
| Timing | Int | 0 \= single location request 1 \= periodic location request |
| Period | Int | Polling time (seconds) |
| Devices | String Array | Array of Device IDs to request locations |
| Users | String Array | Array of User IDs to request locations |
| Groups | String Array | Array of Group IDs to request locations |
| Example: { "MessageID": "GPS\_DEVICE\_REQUEST", "RequestID": "dKeK0ROGQ0CNI9LdOfg6ug==", "Timing": 0, "Period": 60, "Devices": \[ "aTqoCHxVp1sUhl4YrlbTEw==" \] } |  |  |

## **Message “GPS\_DEVICE\_CANCEL”**

Sent from client to server to cancel periodic location request previously initiated by GPS\_DEVICE\_REQUEST message.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “GPS\_DEVICE\_CANCEL” |
| RequestID | String | Unique ID generated for each cancel location request. Guid encoded to Base64. |
| CancelRequestID | String | Request ID previously sent in GPS\_DEVICE\_REQUEST message for periodic location polling. Guid encoded to Base64. |
| Example: { "MessageID": "GPS\_DEVICE\_CANCEL", |  |  |

## **Message “GPS\_RESULT\_TO\_CLIENT”**

Sent from server to client with location data previously requested by GPS\_DEVICE\_REQUEST message.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “GPS\_RESULT\_TO\_CLIENT” |
| DeviceID | String | Device ID of the device provided location data. Guid encoded to Base64. |
| Flags | Int | Bit mask representing kinds of location data available in the message: 1 \= message has altitude 2 \= message has accuracy 4 \= message has speed |
| Latitude | Double | Latitude |
| Longitude | Double | Longitude |
| FromName | String | User name |
| Time | Long | UTC time (UNIX time in ms) |
| Altitude | Double | Altitude |
| Accuracy | Double | Accuracy |
| Speed | Double | Speed |
| Example: { "MessageID": "GPS\_RESULT\_TO\_CLIENT", "DeviceID": "aTqoCHxVp1sUhl4YrlbTEw==", "Flags": 7, "Latitude": 56.524247932977978, "Longitude": 84.9721960054995, "FromName": "Galaxy", "Time": 1553762577524, "Altitude": 76.5020510903999, "Accuracy": 8.0, "Speed": 0.0 } |  |  |

## **Message “GPS\_SERVER\_REQUEST”**

Sent from server to client to request location data from the client.

| Parameter | Type | Value |
| :---- | :---- | :---- |

| MessageID | String | “GPS\_SERVER\_REQUEST” |
| :---- | :---: | :---- |
| Timing | Int | 0 \= single location request 1 \= periodic location request |
| Period | Int | Polling time (seconds) to report the location |
| Distance | Double | Report location each number of meters specified in Distance. |
| Example: { "MessageID": "GPS\_SERVER\_REQUEST", "Timing": 1, "Period": 30, "Distance": 100.0, } |  |  |

## **Message “GPS\_RESULT\_TO\_SERVER”**

Sent from client to server in response to “GPS\_SERVER\_REQUEST” message.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “GPS\_RESULT\_TO\_SERVER” |
| Flags | Int | Bit mask representing kinds of location data available in the message: 1 \= message has altitude 2 \= message has accuracy 4 \= message has speed |
| Latitude | Double | Latitude |
| Longitude | Double | Longitude |
| FromName | String | User name |
| Altitude | Double | Altitude |
| Accuracy | Double | Accuracy |
| Speed | Double | Speed |
| Example: { "MessageID": "GPS\_RESULT\_TO\_SERVER", "Flags": 7, "Latitude": 56.524247932977978, "Longitude": 84.9721960054995, "FromName": "Galaxy", "Altitude": 76.5020510903999, "Accuracy": 8.0, "Speed": 0.0 |  |  |

# Message Exchange Routine

Message Exchange Routine contains set of messages to exchange text, image or file messages in WalkieFleet.

## **Message “STORAGE\_JOB\_REQUEST”**

Sent from client to server to transmit chat message. Sent from server to client to deliver chat message. For chat message of TEXT type, STORAGE\_JOB\_REQUEST contains all message data in Title property. For chat messages of IMAGE and FILE types, STORAGE\_JOB\_REQUEST only defines size of file to be sent and size of preview image. Preview and file data are later sent in STORAGE\_JOB\_CONTENT message.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “STORAGE\_JOB\_REQUEST” |
| JobId | String | Chat message ID generated by sending party. Used along chat message delivery life cycle. Guid encoded to Base64. |
| Title | String | Text message |
| Sequence | Int | Sequence of this chat message in scope of whole conversation between sending and receiving parties. Sequence is not specified while sending chat message, but assigned by server in “STORAGE\_JOB\_STATE” message / State \= 30 (server confirms chat message acceptance) |
| JobType | Int | Type of transmitted message 0 – text message 1 – image file (should be accompanied with preview image) 4 – file (any file) |
| JobState | Int | States applicable to STORAGE\_JOB\_REQUEST: 10 \= Sending (assumed by default in outgoing message) |

|  |  | 20 \= Message sent. Arrives in incoming message. Must be responded with STORAGE\_JOB\_STATE message / JobState \= 50 (Message accepted by client) |
| :---- | ----- | :---- |
| ConversationType | Int | – private – group |
| FromName | String | User name sending a message |
| ToName | String | User name or group name receiving a message |
| GroupID | String | Group ID. Specified for group message Guid encoded to Base64. |
| ToDeviceID | String | Device ID receiving a message. Specified for private message. Guid encoded to Base64. |
| ToUserID | String | User ID receiving a message. Specified for private message. Guid encoded to Base64. |
| FileName | String | FileName without full path. Applicable for Image and File message types. |
| DataLen | Long | File size in bytes |
| PreviewLen | Long | Preview image size in bytes. Max preview image is 300x300 pixels |
| Example: { "MessageID": "STORAGE\_JOB\_REQUEST", "JobID": "M1CU+lJM4EqNUMopmcDUwQ==", "Sequence": 1, "ConversationType":1, "GroupID":"eAcAJ93VmUKNS1B91Zr/kw==", "JobType": 4, "JobState": 20, "FileName": "myfile.txt", "Title": "myfile.txt to GROUP 2", "PreviewLen": 0, "DataLen": 2035, "Time":1554002426184, "FromName": "user1", "ToName": "GROUP 2" } |  |  |

## **Message “STORAGE\_JOB\_STATE”**

Sent from client to server or from server to client to indicate certain state of chat message delivery.

| Parameter | Type | Value |
| :---- | :---- | :---- |

| MessageID | String | “STORAGE\_JOB\_STATE” |
| :---- | ----- | :---- |
| States | Object Array | Array of states sent or delivered in STORAGE\_JOB\_STATE message. |
| State Object |  |  |
| JobId | String | Chat message ID. Guid encoded to Base64. |
| JobSequence | Int | Sequence of this chat message in scope of whole conversation between sending and receiving parties. |
| JobState | Int | States applicable to STORAGE\_JOB\_STATE: 30 – server confirms chat message acceptance 50 – client confirms chat message receival 60 – server reports to client about private message delivery to destination party (not applicable for group message) |
| Example: { "MessageID": "STORAGE\_JOB\_STATE", "States": \[ { "JobID": "ME17jpSVY026c7dZ5hT2YA==", "JobSequence": 1, "JobState": 30 }\] } |  |  |

## **Message “STORAGE\_JOB\_CONTENT\_REQUEST”**

Sent from server to client (client to server) to request content of preview or file. Applicable for chat messages of type IMAGE or FILE. In response to STORAGE\_JOB\_CONTENT\_REQUEST client (server) should send corresponding blocks of data by means of STORAGE\_JOB\_CONTENT message.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “STORAGE\_JOB\_CONTENT\_REQUEST” |
| JobId | String | Chat message ID. Guid encoded to Base64. |
| ContentType | Int | – preview data – file data |
| Example: { "MessageID": "STORAGE\_JOB\_CONTENT\_REQUEST", "JobID": "IKQQ5VeKuU+vxsfABSRWTg==", "ContentType": 0 |  |  |

## **Message “STORAGE\_JOB\_CONTENT”**

Sent from server to client to deliver file content to client. Sent from client to server to provide file content to server. Maximum data block to be sent is 8192 bytes. Big files should be split correspondingly and sent in multiple messages.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “STORAGE\_JOB\_CONTENT” |
| JobId | String | Chat message ID. Guid encoded to Base64. |
| ContentType | Int | – preview data – file data |
| DataFlags | Int | – more blocks to be sent after – last block |
| Example: { "MessageID": "STORAGE\_JOB\_CONTENT", "JobID": "IKQQ5VeKuU+vxsfABSRWTg==", "ContentType": 0, "DataFlags": 0, "Data": "dT1IGBque9CvkPMTrcAHR7h=" } |  |  |

## **Message “STORAGE\_STATUS\_QUERY”**

Sent from server to client to indicate certain state of chat conversations once after successful login.

| Parameter | Type | Value |
| :---- | ----- | :---- |
| MessageID | String | “STORAGE\_STATUS\_QUERY” |
| ConversationStates | Object Array | Array of states for each conversation (group and private) which the device participates. |
| Conversation State Object |  |  |
| ConversationID | String | Conversation ID. Guid encoded to Base64. |
| Type | int | – private – group |
| ActiveJobStates | Object Array | Array of states for each active Job. |
| Job State Object |  |  |
| JobID | String | Job ID. Guid encoded to Base64. |

| JobSequence | Int | Sequence of this chat message in scope of whole conversation between sending and receiving parties. |
| :---- | :---: | :---- |
| JobState | Int | States applicable to STORAGE\_JOB\_STATE: 30 – server confirms chat message acceptance 50 – client confirms chat message receival 60 – server reports to client about private message delivery to destination party (not applicable for group message) |
| Reason | int | 2 \- FIRST\_AVAILABLE |
| Example: { "MessageID": "STORAGE\_STATUS\_QUERY", "ConversationStates": \[ { "ConversationID": "rj8h2J0o4ESnhspEndedTA==", "Type": 1, "ActiveJobStates": \[ { "JobID": "0o+eFUaC+EqjscjpaqbKHA==", "JobSequence": 1, "JobState": 50, "Reason": 2 } \] } \] } |  |  |

## **Message “STORAGE\_STATUS\_RESPONSE”**

Sent from client to server in response to STORAGE\_STATUS\_QUERY message to indicate certain state of chat conversations.

| Parameter | Type | Value |
| :---- | ----- | :---- |
| MessageID | String | “STORAGE\_STATUS\_RESPONSE” |
| ConversationStates | Object Array | Array of states for each conversation (group and private) which the device participates. |
| State Object |  |  |
| ConversationID | String | Conversation ID. Guid encoded to Base64. |
| Type | int | – private – group |

| ActiveJobStates | Object Array | Array of states for each active Job. |
| :---- | ----- | :---- |
| Job State Object |  |  |
| JobID | String | Job ID. Guid encoded to Base64. |
| JobSequence | Int | Sequence of this chat message in scope of whole conversation between sending and receiving parties. |
| JobState | Int | States applicable to STORAGE\_JOB\_STATE: 30 – server confirms chat message acceptance 50 – client confirms chat message receival 60 – server reports to client about private message delivery to destination party (not applicable for group message) |
| Reason | int | 3 \- LAST\_AVAILABLE |
| Example: { "MessageID": "STORAGE\_STATUS\_QUERY", "ConversationStates": \[ { "ConversationID": "rj8h2J0o4ESnhspEndedTA==", "Type": 1, "ActiveJobStates": \[ { "JobID": "p0O6ftbb30mdPLEtoafF+g==", "JobSequence": 401, "JobState": 50, "Reason": 3 } \] } \] } |  |  |

# User Avatar Control

User avatar is a JPG image assigned to user account on a specific mobile device. Avatar image is taken as a photo on a device and not strictly related to certain user. In general, the same user can have different avatars on different devices.

Note\! Avatar is identified only by avatar hash based on image data.

## **Retrieving User Avatars**

Steps to receive avatar images from online devices:

1. AvatarHash property arrives in scope of DATAEX message, DataType \= 10 (Device object).

2. If image corresponding to AvatarHash is not saved locally, then send Message DATAEX formatted as follows:

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “DATAEX” |
| DataType | Int | 20 (QUERYAVATAR) |
| Operation | Int | 0 (INITIALIZE) |
| Hash | String | Avatar hash value retrieved for a device |
| Example: { "MessageID": "DATAEX", "DataType": 20, "Operation": 0, "Hash": "ae09c72ffa4396c266d048aa0a9d5e4e" } |  |  |

3. In response to query avatar server sends following message:

| Parameter | Type | Value |
| :---- | ----- | :---- |
| MessageID | String | “DATAEX” |
| DataType | Int | 21 (AVATARRESPONSE) |
| Operation | Int | 0 (INITIALIZE) |
| DataObjects Hash Data | Object String String | Array of avatar objects Device avatar hash Avatar data (byte array) |
| Example: { "MessageID": "DATAEX", "DataType": 21, "Operation": 0, "DataObjects": \[ { "Hash": "ae09c72ffa4396c266d048aa0a9d5e4e", "Data": "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAoHBwgHBgoICAgLCgoLDhgQDg0NDh0VFhEYIx8lJCIfIiEm KzcvJik0KSEiMEExNDk7Pj4+JS5ESUM8SDc9Pjv/2wBDAQoLCw4NDhwQEBw7KCIoOzs7Ozs7Ozs7Ozs7O zs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozv/wAARCAGQAZA…" } \] } |  |  |

It is recommended to save Data property value to JPG file and use Hash property value as the file name. Note\! Before sending query for avatar make sure to check if avatar with such hash is already saved locally.

## **Sending User Avatar**

User avatar prepared on a native WalkieFleet Android application is a square JPG image 400 x 400 pixels. It is recommended to do the same in 3rd party applications.

Steps to send avatar to server:

1. Calculate avatar hash. Hash is calculated by MD5 algorithm. Sample code in Java:

   public static byte\[\] GetMd5(byte\[\] data)

   {

   byte\[\] result \= null;

   try

   {

   MessageDigest md \= MessageDigest.getInstance("MD5"); result \= md.digest(data);

   }

   catch (NoSuchAlgorithmException e)

   {

   }

   return result;

   }

2. Avatar hash value should be sent in scope of DEVICE\_CONFIG message (see more details in

   Message “DEVICE\_CONFIG” section)

3. In case if avatar with the given hash is not available on server yet, server sends request for avatar to the client in following message.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “DATAEX” |
| DataType | Int | 20 (QUERYAVATAR) |
| Operation | Int | 0 (INITIALIZE) |
| Hash | String | Avatar hash value retrieved for a device |
| Example: { "MessageID": "DATAEX", "DataType": 20, "Operation": 0, "Hash": "ae09c72ffa4396c266d048aa0a9d5e4e" } |  |  |

4. In response to query avatar client sends following message to server:

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “DATAEX” |
| DataType | Int | 21 (AVATARRESPONSE) |

| Hash | String | Hash value |
| :---- | :---: | :---- |
| Data | String | Avatar data (byte array) |
| Example: { "MessageID": "DATAEX", "DataType": 21, "Hash": "ae09c72ffa4396c266d048aa0a9d5e4e", "Data": "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAoHBwgHBgoICAgLCgoLDhgQDg0NDh0VFhEYIx8lJCIfIiEm KzcvJik0KSEiMEExNDk7Pj4+JS5ESUM8SDc9Pjv/2wBDAQoLCw4NDhwQEBw7KCIoOzs7Ozs7Ozs7Ozs7O zs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozv/wAARCAGQAZA…"oOzs7Ozs7Ozs7Ozs7O zs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozv/wAARCAGQAZA…" } |  |  |

# Other Messages Call Alert Routine

## **Message “COMMAND\_REQUEST”**

Sent from client to server to initiate call alert.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “COMMAND\_REQUEST” |
| ID | String | Request ID. Guid encoded to Base64, should be unique. |
| Time | Long | UTC time (UNIX time in ms) |
| Type | int | – CallAlert – RadioCheck |
| DeviceID | String | Device ID. Guid encoded to Base64. |
| UserID | String | User ID. Guid encoded to Base64. |

## **Message “COMMAND\_RESPONSE”**

Sent from client (receiver) to server and then from server to client (sender) in response to COMMAND\_REQUEST message to indicate certain state of request.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “COMMAND\_RESPONSE” |
| ID | String | Request ID. Guid encoded to Base64 |
| Type | int | 1 – CallAlert 2 – RadioCheck |
| State | int | 0 \- PROCESSING (from client to server), 1 – TIMEOUT (from server to client), 2 – COMPLETE (from server to client) |
| Result | int | 0 – NONE For future use |
| Example: { "MessageID": "COMMAND\_RESPONSE", "ID": "9UkGV4nrVkq1dKPvt2XeqA==", "Type": 1, "State": 1, "Result": 0 } |  |  |

UTC time conversion (For C\#)

public static long ConvertUtcDateTimeToJavaMiliSeconds(DateTime utcTime)  
{

DateTime utcBaseTime \= new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc); return (long) (utcTime.Subtract(utcBaseTime).TotalMilliseconds);

}

public static DateTime ConvertJavaMiliSecondsToUTCDateTime(long javaMs)  
{  
DateTime utcBaseTime \= new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc); return utcBaseTime.Add(TimeSpan.FromMilliseconds(javaMs));  
}

## **Message “COMMAND\_CONFIRM”**

Sent from client to server in response to COMMAND\_RESPONSE message to indicate that the response is accepted.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “COMMAND\_CONFIRM” |
| ID | String | Request ID. Guid encoded to Base64 |
| Example: { "MessageID": "COMMAND\_CONFIRM", "ID": "9UkGV4nrVkq1dKPvt2XeqA==", } |  |  |

## **Message “PING”**

Sent from server to client at the time frame specified in PingTimeout parameter of DEVICE\_CONTEXT message. In case if PING is not arriving to client at the given time frame, it is highly recommended for client to reconnect server.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “PING” |
| Example: { "MessageID": "PING" } |  |  |

# RTP Voice Streaming

Voice transmission and receival routines are implemented in sample applications. Please analyze sample source codes to understand and port it to your application.

## **Important tips:**

1. Voice is transmitted over UDP ports and encapsulated into RTP protocol.

2. Voice is encoded by a-Law or u-Law algorithms, which is specified in DEVICE\_CONFIG message.

3. Voice data transmitted from client are designated to server Voice UDP port defined in network settings. Server Voice UDP port number arrives to client in SERVER\_CONFIG message.  
4. When incoming voice packets are expected to arrive, client must send empty RTP packet to server to start getting the voice. By sending empty RTP packet client reports to server correct client UDP port to send voice data to.

# Group Patches

All Group Patch operations (Add patch, Update patch (change state and contents), Remove patch) are initiated by GROUP\_PATCH\_UPDATE message from a dispatcher to server.

## **Message “GROUP\_PATCH\_UPDATE”**

Sent from dispatcher to server to initiate patch operation.

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “GROUP\_PATCH\_UPDATE” |
| ID | String | Grpoup Patch ID. Guid encoded to Base64, should be unique. |
| Name | String | Group Patch Name |
| Enabled | bool | true – Enabled, false – Disabled |
| SubGroups | Object | Array of subgroup objects |
| Operation | int | (ADD), (UPDATE), (REMOVE) |
| Example: { "ID": "4018fdc8-f301-4473-9454-9a069e0c841f", "Name": "Group Patch", "Enabled": true, "SubGroups": \[ { "NetworkID": "46b566d3-8d87-4c2a-b708-797baccc0c0b", "GroupID": "5ea11e76-f2f4-4b5e-84d4-125126f9ae99" }, { "NetworkID": "46b566d3-8d87-4c2a-b708-797baccc0c0b", "GroupID": "73874e27-3969-4920-ade0-99bb9a8ae97b" }, { "NetworkID": "bf99af1e-4c9a-4658-b2dc-41aebaea8ffe", "GroupID": "e2948389-47db-41d4-b96a-8014c00e0e49" } \], "Operation": 1 } |  |  |

Upon successful connection dispatcher gets list of all existing group patches in form of DATAEX message. Each change to the group patches (via GROUP\_PATCH\_UPDATE) also followed by corresponding DATAEX message from server to dispatcher:

| Parameter | Type | Value |
| :---- | :---: | :---- |
| MessageID | String | “DATAEX” |
| DataType | Int | 18 (GROUP\_PATCHES) |
| Operation | Int | 0 (INITIALIZE), 1 (ADD), 2 (REMOVE), 3 (CHANGE) |
| DataObjects | Object | Array of group patch objects |
| Example: { "MessageID": "DATAEX", "DataType": 18, "Operation": 1, "DataObjects": \[ { "ID": "yP0YQAHzc0SUVJoGngyEHw==", "Name": "Group Patch", "Enabled": true, "SubGroups": \[ { "NetworkID": "02a1RoeNKky3CHl7rMwMCw==", "GroupID": "dh6hXvTyXkuE1BJRJvmumQ==" }, { "NetworkID": "02a1RoeNKky3CHl7rMwMCw==", "GroupID": "J06Hc2k5IEmt4Jm7morpew==" }, { "NetworkID": "Hq+Zv5pMWEay3EGuuuqP/g==", "GroupID": "iYOU4ttH1EG5aoAUwA4OSQ==" } \] } \] } |  |  |

