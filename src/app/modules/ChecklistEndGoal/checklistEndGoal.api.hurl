# create checklist / endgoals
POST {{port8012}}/checklist-end-goals/create
#Authorization: {{ashsrahim}}
Authorization: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjY5NWU3MGU4YThmM2JlOTZmZWNlNmM2YyIsImVtYWlsIjoic2FyYUBtZXJlcG9zdC5jb20iLCJyb2xlIjoiTUVOVEVFIiwiaWF0IjoxNzY3Nzk2OTY4LCJleHAiOjE3NjkwOTI5Njh9.5AfVcMVvcYG7AN9kiPQt7pMyG8itCMcrEadOc7r9yfo

Content-Type: application/json

{
 "title":"Wants to be a nice father",
 "description": "Study 8 am to 11 am before going to school. And ready for submission.",
 "type": "ENDGOALS"
}

# get all checklist/ endgoals

GET  {{port8012}}/checklist-end-goals/694a254aad128cabeaf7412f?type=ENDGOALS&page=1&limit=10&sortBy=title&sortOrder=asc
#Authorization: {{ashRaisa}}
Authorization: {{ashsrahim}}





GET  {{port8012}}/checklist-end-goals?type=CHECKLIST&page=1&limit=10&sortBy=title&sortOrder=asc
Authorization: {{ashRaisa}}



# update checklist
PATCH  {{port8012}}/checklist-end-goals/status
Authorization: {{ashsrahim}}
#/Authorization: {{ashRaisa}}

Content-Type: application/json

{
 "checklistId": "6953996326ae93e4654f0a39",
 "status": "COMPLETE",
 "title": "Read 4 h",
 "description":"Study 4h at night",
 "type": "CHECKLIST"
}


# delete
DELETE  {{port8012}}/checklist-end-goals/694fa0aa8a0113dcfa949157

#Authorization: {{ashsrahim}}
Authorization: {{ashRaisa}}
