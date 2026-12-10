# AI-Powered Speech to Fields with Alpha TransForm

This example demonstrates how to integrate artificial intelligence into an Alpha TransForm application using the TransForm Programming Language (TPL) and the Google Gemini API to automatically populate form fields from spoken observations.

Instead of manually entering information into individual form fields, an inspector presses the Start Dictation button and describes the condition of a vehicle in natural language. The application sends the audio recording to Gemini, which interprets the spoken information and returns structured data. TPL then automatically populates the appropriate form fields.

Unlike conventional speech-to-text functionality, which converts spoken words into a block of text, Speech to Fields interprets the meaning of the recording and distributes the information across multiple form fields, including numeric fields, text fields, and button lists.

The inspector can make multiple recordings during an inspection. Information from each recording is used to update the relevant fields without clearing previously entered information. Additional inspection notes are appended to existing notes.

The example illustrates how developers can extend TransForm's built-in data collection capabilities by integrating external AI services without having to develop a separate server application or middleware.

A complete form definition is provided, allowing you to install and run the example without manually creating form fields or writing any TPL code.

## What You Will Learn

This example demonstrates several useful TPL programming techniques:

- Executing custom TPL code from an action button.
- Recording audio using `recordAudio()`.
- Working with Base64-encoded audio and MIME types.
- Configuring reusable server-side API request templates.
- Calling an external REST API using `ajaxSendRequestFromServer()`.
- Constructing prompts for an AI service.
- Interpreting natural language observations using AI.
- Requesting structured JSON responses from an AI model.
- Parsing nested JSON responses using `JSONparse()`.
- Removing Markdown code fences from AI-generated responses.
- Validating response structures before accessing nested properties.
- Reading and setting form field values.
- Populating button-list fields using AI-generated values.
- Preserving existing form data when new information is collected.
- Appending information to existing text fields.
- Displaying and dismissing progress messages.
- Handling errors and validating responses.
- Using early return statements to simplify error handling.

These techniques can be applied to many other TransForm applications beyond vehicle inspections.

## Files in This Directory

| File | Description |
|---|---|
| `README.md` | Installation instructions and technical explanation. |
| `form-definition.json` | Complete TransForm form definition, including all fields, properties, and TPL code. |
| `SpeechToFields.tpl` | A separate copy of the TPL source code for reference and study. |
| `sample-prompts.md` | Sample dictation scripts and suggested test cases. |

The shared Gemini API request templates are located in the [shared/gemini](../../shared/gemini/) directory.

## Prerequisites

To run this example, you will need:

- An Alpha TransForm account.
- Permission to create and edit form types.
- Permission to modify Other Account Settings in TransForm Central.
- A Google Gemini API key.
- A device with a microphone and support for TransForm audio recording.
- Permission for the TransForm Form Filler to access the device's microphone.
- Internet connectivity when performing the AI analysis.

A Gemini API key can be obtained through [Google AI Studio](https://aistudio.google.com/apikey).

Depending on your Google account and API usage, charges may apply.

## Installation

Installing this example involves two tasks:

1. Configure the shared Gemini API request templates in your TransForm account.
2. Create a new form type using the supplied form definition.

The supplied form definition includes all fields, form properties, action buttons, and custom TPL code. You do not need to create any fields manually or enter code into the TPL editor.

### Step 1: Configure the Gemini API

Follow the installation instructions in the [Google Gemini Integration README](../../shared/gemini/README.md).

The shared Gemini configuration includes two server-side request templates:

- `GeminiText` for text-based requests.
- `GeminiMedia` for requests containing media and accompanying text instructions.

This example uses the `GeminiMedia` template to send an audio recording and instructions to Gemini.

The same request template is used by the [AI-Powered Weld Inspection example](../ai-weld-inspection/README.md) to send photographs to Gemini.

If you have already installed the shared Gemini configuration for another TransForm example, you can skip this step, provided that the `GeminiMedia` request template is installed.

The Gemini request templates only need to be installed once per TransForm account.

### Step 2: Create a New Form Type

1. Sign in to TransForm Central.
2. Select the **Design** tab.
3. Create a new blank form type.
4. In the Form Properties screen, locate and expand the **Advanced Features** section.
5. Click **Edit Entire Definition As Raw JSON**.

This opens the Form JSON Properties screen, which contains the complete JSON definition of the new blank form type.

**Important:** Select **Edit Entire Definition As Raw JSON**, not **Edit Commands As Raw JSON**. The entire definition includes the form properties and custom TPL code in addition to the form commands and fields.

### Step 3: Import the Form Definition

1. Open the supplied [form-definition.json](form-definition.json) file in this repository.
2. Copy the entire contents of the file.
3. Return to the Form JSON Properties screen in TransForm Central.
4. Select and delete all the existing JSON in the editor.
5. Paste the contents of `form-definition.json` into the editor.
6. Click **Save**.

The blank form type will be replaced with the complete Speech to Fields form, including:

- Form name and identifier.
- All required form fields and their properties.
- Button lists and their permitted values.
- The Start Dictation action button.
- The Submit Inspection Report button.
- The complete custom TPL code.

There is no need to open the TPL editor, enable custom code manually, or configure individual fields.

### Step 4: Save the Form Type to the Server

Click the save option above the Form Types list to save your changes to the TransForm server.

If you already have the TransForm Form Filler open, refresh the form definitions so that the new form type becomes available.

The application is now ready to use.

## Running the Example

1. Open the TransForm Form Filler.
2. Create a new instance of the Speech to Fields form.
3. Press **Start Dictation**.
4. Describe the condition of the vehicle in your own words.
5. Complete the audio recording.
6. Wait for the AI analysis to complete.
7. Review the automatically populated inspection fields.
8. Repeat the dictation process to provide additional observations or corrections, if desired.
9. Edit or supplement the results manually as necessary.
10. Press **Submit Inspection Report** when the inspection is complete.

The application displays a progress message while Gemini analyzes the recording. When the analysis is complete, the progress message disappears and the appropriate inspection fields are populated automatically.

You do not need to speak in a particular order, read the field labels aloud, or use the exact wording of the available button-list choices.

Gemini interprets the spoken observations and maps them to the appropriate form fields and permitted values.

## Example Dictation

For an initial test, try saying:

> Vehicle ABC123 has 68,450 miles on it. The fuel tank is three-quarters full. The left front tire is badly worn. The other three tires are in good condition. The oil warning light is on.

The expected results are:

| Field | Expected Value |
|---|---|
| Vehicle ID | ABC123 |
| Mileage | 68450 |
| Fuel Level | 3/4 |
| Left Front Tire | Fail |
| Right Front Tire | Pass |
| Left Rear Tire | Pass |
| Right Rear Tire | Pass |
| Headlights | Unchanged |
| Brake Lights | Unchanged |
| Oil Warning Light | On |
| Inspection Notes | A summary of the reported problems. |

Notice that the inspector did not explicitly say that the left front tire failed inspection. Gemini interprets the description of a badly worn tire and maps it to the appropriate inspection result.

The inspector also did not mention the headlights or brake lights. These fields are left unchanged rather than being assigned assumed inspection results.

### Adding More Information

Press Start Dictation again and say:

> The headlights are working properly, but the brake lights are not working.

The application should update the Headlights field to Pass and the Brake Lights field to Fail.

The previously entered vehicle ID, mileage, fuel level, tire conditions, and oil warning light status should remain unchanged.

Any new inspection notes returned by Gemini are appended to the existing notes.

### Correcting Information

Press Start Dictation again and say:

> Correction. The vehicle mileage is actually 68,540.

The Mileage field should be updated to 68540 without clearing the other inspection results.

This allows an inspector to collect information progressively, rather than having to describe the entire inspection in a single recording.

Additional sample dictation scripts are provided in [sample-prompts.md](sample-prompts.md).

Actual results may vary depending on the recording and the AI model.

## How It Works

The application performs the following operations:

1. The inspector presses the Start Dictation button.
2. TPL records the inspector's spoken observations using `recordAudio()`.
3. The recording is returned as Base64-encoded audio together with its MIME type.
4. TPL constructs a prompt describing the inspection fields, permitted values, and expected response format.
5. TPL calls `ajaxSendRequestFromServer()` to send the prompt and audio recording to Google Gemini.
6. Gemini interprets the spoken observations and returns structured inspection results.
7. TPL validates the response and extracts the generated text.
8. TPL removes optional Markdown code fences and parses the generated JSON.
9. Valid inspection results are automatically entered into the appropriate form fields.
10. Previously entered information is preserved when the new recording does not contain information for those fields.
11. Additional inspection notes are appended to existing notes.

The inspector can then review the results, make additional recordings, or manually edit the form before submitting it.

## Understanding the Form Design

The supplied form definition contains the following fields.

These are provided for reference. You do not need to create them manually.

| Field Label | Field Name | Field Type |
|---|---|---|
| Vehicle ID | `vehicleId` | Text |
| Mileage | `mileage` | Number |
| Fuel Level | `fuelLevel` | Button List |
| Left Front Tire | `leftFrontTire` | Button List |
| Right Front Tire | `rightFrontTire` | Button List |
| Left Rear Tire | `leftRearTire` | Button List |
| Right Rear Tire | `rightRearTire` | Button List |
| Headlights | `headlights` | Button List |
| Brake Lights | `brakeLights` | Button List |
| Oil Warning Light | `oilWarningLight` | Button List |
| Inspection Notes | `inspectionNotes` | Text |

The fields are organized into sections covering general vehicle information, tire inspection, lights and indicators, and additional notes.

### Button-List Values

The button-list fields accept predefined values.

| Field | Permitted Values |
|---|---|
| Fuel Level | Empty, 1/4, 1/2, 3/4, Full |
| Tire Conditions | Pass, Fail, N/A |
| Headlights | Pass, Fail, N/A |
| Brake Lights | Pass, Fail, N/A |
| Oil Warning Light | On, Off |

The AI prompt instructs Gemini to return values that match these choices exactly, including spelling and capitalization.

The TPL code also checks the returned values before assigning them to the corresponding fields.

### Action Button

The form contains an action button with the following properties:

| Property | Value |
|---|---|
| Button Label | Start Dictation |
| Button Action Name | `SpeechToFields` |

Custom TPL code is enabled for the form type.

### Important: Action Button Names

Use an alphanumeric action name beginning with a letter. Avoid spaces and underscores in action button names.

The corresponding TPL event handler is:

```text
ON *button_SpeechToFields

    ' Custom code goes here

ENDON
```

When the user presses the Start Dictation button, TransForm executes the code contained within this event handler.

## Understanding the TPL Code

The complete TPL source code is included in the form definition.

A separate copy is provided in [SpeechToFields.tpl](SpeechToFields.tpl) for reference and study.

If you would like to examine or modify the code within TransForm Central:

1. Select the Speech to Fields form in the Form Designer.
2. Expand Advanced Features.
3. Click Edit Custom Code.

The following sections explain the principal techniques used in the application.

### Recording Audio

TPL provides the `recordAudio()` function for capturing audio from the device's microphone.

```text
ainfo = recordAudio("Describe the condition of the vehicle")
```

The function returns an object containing information about the recording.

The application uses the following properties:

| Property | Description |
|---|---|
| `state` | Indicates the outcome of the recording operation. |
| `mimeType` | Identifies the audio format. |
| `base64` | Contains the Base64-encoded audio data. |

The application checks whether the recording was completed successfully before proceeding.

```text
IF ainfo.state != "recorded"
    return
ENDIF
```

If the user cancels the recording, the event handler terminates without sending a request to Gemini or modifying the form fields.

The application also checks that the audio data and MIME type are available.

```text
IF !ainfo.base64
    msgShowBasic("No Audio", "No audio data was recorded. Please try again.")
    return
ENDIF

IF !ainfo.mimeType
    msgShowBasic("Audio Error", "The audio format could not be determined.")
    return
ENDIF
```

These checks prevent the application from sending an incomplete audio request.

### Working with Base64 Audio

Base64 is a method of representing binary data, such as an audio recording, as a string of text.

This allows the audio data to be included in a JSON request sent to an external API.

During testing, the recording returned the following MIME type:

```text
audio/mp4
```

Unlike the `imageAsBase64()` function used in the Weld Inspection example, `recordAudio()` provides the MIME type and Base64 data as separate properties.

There is therefore no need to extract these values from a data URL.

The application uses the MIME type returned by the recording function rather than assuming that every recording uses the same audio format.

### Constructing the AI Prompt

The TPL code constructs a text prompt that tells Gemini what information to extract from the recording and how to format its response.

The prompt begins by defining the task:

```text
prompt = "You are a vehicle inspection assistant. "
prompt = prompt & "Listen to the audio recording and extract the vehicle inspection information. "
```

The remaining instructions define the expected JSON properties, data types, permitted values, and rules for handling missing information.

The requested JSON properties correspond to the form fields.

| Property | Expected Type | Permitted Values or Description |
|---|---|---|
| `vehicleId` | String | Vehicle identifier |
| `mileage` | Number | Mileage without commas |
| `fuelLevel` | String | Empty, 1/4, 1/2, 3/4, Full |
| `leftFrontTire` | String | Pass, Fail, N/A |
| `rightFrontTire` | String | Pass, Fail, N/A |
| `leftRearTire` | String | Pass, Fail, N/A |
| `rightRearTire` | String | Pass, Fail, N/A |
| `headlights` | String | Pass, Fail, N/A |
| `brakeLights` | String | Pass, Fail, N/A |
| `oilWarningLight` | String | On, Off |
| `inspectionNotes` | String | Summary of reported problems or additional observations |

Any of these properties may contain a JSON `null` value when the corresponding information was not provided.

The prompt also includes several important instructions:

```text
prompt = prompt & "Use null for information that was not provided. "
prompt = prompt & "Never assume an inspection item passes if it was not mentioned. "
prompt = prompt & "All choice values must match the specified spelling and capitalization exactly. "
prompt = prompt & "Do not include markdown, code fences, or explanatory text."
```

These instructions help Gemini return information in a format that can be processed by TPL.

The instruction to return `null` for missing information is particularly important because the application supports multiple recordings during the same inspection.

The prompt is defined in the TPL code rather than in the Gemini request template. This allows the same server-side request template to be reused for many different applications.

### Natural Language Interpretation

One of the most useful aspects of this example is that Gemini does more than simply transcribe the recording.

It interprets the meaning of spoken observations and converts them into values appropriate for the form.

For example:

| Spoken Observation | Expected Structured Value |
|---|---|
| The tank is about half full. | `fuelLevel`: `"1/2"` |
| We have three-quarters of a tank. | `fuelLevel`: `"3/4"` |
| The left front tire is flat. | `leftFrontTire`: `"Fail"` |
| All four tires look good. | All four tire fields: `"Pass"` |
| The headlights are working fine. | `headlights`: `"Pass"` |
| The brake lights aren't working. | `brakeLights`: `"Fail"` |
| The oil warning light is illuminated. | `oilWarningLight`: `"On"` |
| The vehicle has sixty-eight thousand miles. | `mileage`: `68000` |

These are illustrative mappings. Actual AI-generated results may vary.

This approach makes it possible for users to describe their observations naturally without having to memorize the form's field names or available choices.

### Calling the Gemini API

The following TPL statement calls the server-side request template:

```text
r = ajaxSendRequestFromServer("GeminiMedia", prompt, ainfo.mimeType, ainfo.base64)
```

The first argument identifies the request template configured in Other Account Settings.

The remaining arguments supply the information required by the template:

| Argument | Value |
|---|---|
| 1 | Text prompt containing the inspection instructions. |
| 2 | Audio MIME type. |
| 3 | Base64-encoded audio data. |

The returned object contains information about the request, including the response text, HTTP status, and any request errors.

The Gemini API key is supplied by the TransForm server and does not need to be included in the form's TPL code.

This approach separates the API configuration from the application logic. The API endpoint, model, authentication credentials, and HTTP request structure are defined in Other Account Settings.

The `GeminiMedia` request template is not specific to audio processing. The same template is used by the Weld Inspection example to send photographs to Gemini.

For more information about configuring and using server-side Gemini requests, see the [shared Gemini integration documentation](../../shared/gemini/README.md).

### Displaying a Progress Message

AI requests may take several seconds to complete.

The example uses `msgShowProgress()` to inform the inspector that the recording is being analyzed.

```text
msgShowProgress("Speech to Fields", "Analyzing your recording...")

r = ajaxSendRequestFromServer("GeminiMedia", prompt, ainfo.mimeType, ainfo.base64)

msgHideProgress()
```

The progress message is dismissed when the request returns, before the application displays any subsequent request error or processes the inspection results.

If an application exits early after displaying a progress message, it should dismiss the progress message before returning.

### Checking for Request Errors

The application checks whether the server request reported an error.

```text
IF r.error
    msgShowBasic("Request Error", r.error)
    return
ENDIF
```

It also checks the HTTP response status.

```text
IF r.status != 200
    msgShowBasic("Gemini API Error", r.responseText)
    return
ENDIF
```

Finally, it verifies that a response body was returned.

```text
IF !r.responseText
    msgShowBasic("Empty Response", "Gemini did not return a response.")
    return
ENDIF
```

These checks help prevent the application from attempting to process an unsuccessful or empty response.

### Parsing the AI Response

Gemini returns a JSON response containing the generated text and additional metadata.

Because the prompt requests a JSON object, the generated text itself contains another JSON object.

The application therefore performs two levels of JSON parsing.

First, it parses the outer Gemini response:

```text
response = JSONparse(r.responseText)
```

The application then checks the structure of the response before attempting to access the generated content.

The complete TPL code uses functions such as `isObj()`, `isArray()`, `isDefined()`, and `len()` to check that the expected objects and arrays are available.

For example:

```text
IF !isArray(response.candidates)
    msgShowBasic("Unexpected Response", "Gemini did not return any response candidates.")
    return
ENDIF

IF len(response.candidates) == 0
    msgShowBasic("Unexpected Response", "Gemini did not return any response candidates.")
    return
ENDIF
```

After validating the response structure, the application extracts the generated text from the first content part of the first response candidate.

The equivalent direct expression is:

```text
resultText = response.candidates[0].content.parts[0].text
```

The complete example performs additional checks before accessing these nested properties.

### Removing Markdown Code Fences

AI models sometimes return JSON surrounded by Markdown code fences, even when the prompt explicitly requests plain JSON.

A code fence consists of three backtick characters. An opening code fence may also include a language identifier such as `json`.

For example, Gemini might return an otherwise valid JSON object surrounded by an opening JSON code fence and a closing code fence.

These additional characters are not part of the JSON object and can interfere with JSON parsing.

The example checks for common opening and closing code fences and removes them before parsing the generated inspection results.

The relevant code is included in [SpeechToFields.tpl](SpeechToFields.tpl).

After removing any recognized code fences, the application parses the generated JSON:

```text
result = JSONparse(resultText)
```

It then checks that the result is an object:

```text
IF !isObj(result)
    msgShowBasic("Invalid Inspection Data", "Gemini did not return a valid inspection object. Please try again.")
    return
ENDIF
```

The supplied Gemini request template does not enforce a JSON response schema at the API level. Instead, the TPL prompt requests a specific JSON structure, and the application performs checks on the returned results.

This keeps the Gemini request template flexible and reusable across different applications.

Production applications may require additional handling for malformed JSON, unexpected formatting, or more complex Gemini response structures.

### Populating Text and Numeric Fields

The application checks whether Gemini returned information for the vehicle identifier before assigning it to the form.

```text
IF isDefined(result.vehicleId)
    IF result.vehicleId != null
        #vehicleId = result.vehicleId
    ENDIF
ENDIF
```

In TPL, the `#` prefix is used to reference form fields.

The Mileage field includes additional validation to ensure that the returned value is numeric and nonnegative.

```text
IF isDefined(result.mileage)
    IF result.mileage != null
        IF isNumber(result.mileage)
            IF result.mileage >= 0
                #mileage = result.mileage & ""
            ENDIF
        ENDIF
    ENDIF
ENDIF
```

The expression `result.mileage & ""` converts the numeric value into a string for assignment to the form field.

If Gemini returns `null` for either property, the corresponding field is not updated.

### Populating Button-List Fields

Button-list fields have predefined permitted values.

Rather than assigning arbitrary AI-generated text to these fields, the example checks whether the returned value matches one of the available choices.

For example, the Fuel Level field is populated using the following code:

```text
IF result.fuelLevel == "Empty"
    #fuelLevel = "Empty"
ENDIF

IF result.fuelLevel == "1/4"
    #fuelLevel = "1/4"
ENDIF

IF result.fuelLevel == "1/2"
    #fuelLevel = "1/2"
ENDIF

IF result.fuelLevel == "3/4"
    #fuelLevel = "3/4"
ENDIF

IF result.fuelLevel == "Full"
    #fuelLevel = "Full"
ENDIF
```

The same technique is used for the tire conditions, headlights, brake lights, and oil warning light.

For example:

```text
IF result.leftFrontTire == "Pass"
    #leftFrontTire = "Pass"
ENDIF

IF result.leftFrontTire == "Fail"
    #leftFrontTire = "Fail"
ENDIF

IF result.leftFrontTire == "N/A"
    #leftFrontTire = "N/A"
ENDIF
```

If Gemini returns `null` or an unexpected value, none of the conditions match and the existing field value remains unchanged.

This technique provides an additional layer of validation beyond the instructions supplied in the AI prompt.

### Preserving Previously Entered Information

The application is designed to support multiple recordings during an inspection.

Each recording may contain information about only a subset of the form fields.

For example, an inspector might initially describe the vehicle identification, mileage, and fuel level. Later, the inspector might record the tire conditions, followed by the lights and indicators.

The application does not clear the form before applying the results of a new recording.

Instead, it updates individual fields only when Gemini returns an appropriate value for those fields.

This is accomplished through two complementary techniques:

- The AI prompt instructs Gemini to return `null` for information that was not provided.
- The TPL code checks returned values before assigning them to the form.

This approach also allows users to combine manual data entry with AI-assisted data entry.

Information entered manually remains in the form unless a subsequent recording supplies a replacement value for that field.

### Appending Inspection Notes

The Inspection Notes field is handled differently from the other fields.

When Gemini returns additional inspection notes, the application appends them to any existing notes rather than replacing the entire field.

```text
IF isDefined(result.inspectionNotes)
    IF result.inspectionNotes != null
        IF result.inspectionNotes != ""
            IF #inspectionNotes
                #inspectionNotes = #inspectionNotes & "; " & result.inspectionNotes
            ELSE
                #inspectionNotes = result.inspectionNotes
            ENDIF
        ENDIF
    ENDIF
ENDIF
```

If the field is empty, the returned notes become the initial value.

If the field already contains information, the new notes are appended using a semicolon and a space as a separator.

This allows observations to accumulate as the inspector works through the inspection.

The example does not attempt to remove duplicate notes or reconcile contradictory observations. If a later recording corrects an earlier observation, the inspector should review and edit the accumulated notes as necessary.

### Reviewing the Results

After processing the inspection results, the application displays a confirmation message.

```text
msgShowBasic("Inspection Updated", "Please review the populated fields before submitting your inspection.")
```

The inspector remains responsible for reviewing the information and making any necessary corrections.

The application does not automatically submit the inspection report after an AI request.

This is an important distinction between simply displaying an AI-generated response and integrating AI into a data collection application.

By populating individual form fields, the application produces structured data that can be stored, searched, exported, analyzed in dashboards, and used in subsequent workflows.

### Error Handling

The example includes checks for several conditions:

- The recording was canceled or not completed.
- No audio data was returned.
- The audio MIME type is missing.
- The server request fails.
- Gemini returns an unsuccessful HTTP response.
- The response body is empty.
- The response does not contain the expected objects or arrays.
- The response does not contain generated text.
- The parsed inspection result is not an object.
- The returned mileage is invalid or negative.
- A returned button-list value does not match a permitted choice.

The example uses early return statements to terminate the event handler when an error occurs.

This technique avoids deeply nested conditional statements and makes the code easier to read and maintain.

Production applications may require additional validation, exception handling, retry logic, and support for other response structures.

## Example AI Response

The following is an illustrative example of the structured JSON generated by Gemini after the initial vehicle inspection recording:

```json
{
    "vehicleId": "ABC123",
    "mileage": 68450,
    "fuelLevel": "3/4",
    "leftFrontTire": "Fail",
    "rightFrontTire": "Pass",
    "leftRearTire": "Pass",
    "rightRearTire": "Pass",
    "headlights": null,
    "brakeLights": null,
    "oilWarningLight": "On",
    "inspectionNotes": "The left front tire is badly worn and the oil warning light is on."
}
```

The application extracts these values and enters them into the corresponding form fields.

The `null` values indicate that information was not provided for the headlights or brake lights.

These fields are therefore left unchanged.

A subsequent recording describing the headlights and brake lights might produce the following response:

```json
{
    "vehicleId": null,
    "mileage": null,
    "fuelLevel": null,
    "leftFrontTire": null,
    "rightFrontTire": null,
    "leftRearTire": null,
    "rightRearTire": null,
    "headlights": "Pass",
    "brakeLights": "Fail",
    "oilWarningLight": null,
    "inspectionNotes": "The brake lights are not working."
}
```

Only the Headlights and Brake Lights fields are updated, and the additional inspection notes are appended to the existing notes.

Actual results will vary depending on the recording and the AI model.

## Suggested Tests

When testing the example, try a variety of spoken observations and conditions.

| Test | Expected Behavior |
|---|---|
| Describe a complete vehicle inspection. | Multiple inspection fields are populated. |
| Describe only the fuel level. | Only the fuel level and any relevant notes are updated. |
| Describe all four tires in a single sentence. | The appropriate tire fields are populated. |
| Provide additional observations in a second recording. | Relevant fields are updated without clearing unrelated fields. |
| Correct a previously entered mileage value. | The Mileage field is updated. |
| Describe an oil leak without mentioning other fields. | Additional inspection notes are appended. |
| Enter information manually before recording. | Manually entered information is preserved unless replacement information is supplied. |
| Cancel the audio recording. | No API request is made and existing form data remains unchanged. |
| Use an invalid API key. | A request or API error message is displayed. |
| Attempt a request without internet connectivity. | A request error message is displayed if the request returns an error. |
| Record speech in a noisy environment. | Results may be less accurate and should be reviewed carefully. |

Additional sample dictation scripts are provided in [sample-prompts.md](sample-prompts.md).

AI-generated interpretations may vary between requests, even when similar observations are supplied.

These are suggested test cases rather than guaranteed outcomes.

## Troubleshooting

### The Form Does Not Appear in the Form Filler

Check that:

- You saved the raw JSON definition.
- You saved the form type changes to the TransForm server.
- You refreshed the form definitions in the Form Filler.
- You are using the correct TransForm account.
- Your user has the appropriate permissions to access the form type.

### The Imported Form Is Missing Fields or Custom Code

Make sure you used **Edit Entire Definition As Raw JSON**, rather than **Edit Commands As Raw JSON**.

The supplied `form-definition.json` file contains the entire form definition, not just the form commands.

Make sure you copied the complete contents of the file and replaced all the existing JSON in the editor.

### The Start Dictation Button Does Nothing

If you have modified the supplied form definition, check that:

- Custom TPL code is enabled for the form type.
- The Button Action Name is `SpeechToFields`.
- The TPL event handler uses the corresponding name.
- The action name does not contain underscores or spaces.
- The TPL code and form definition have been saved.
- The Form Filler is using the latest form definition.

### Audio Recording Does Not Work

Check that:

- The device has a functioning microphone.
- The TransForm Form Filler has permission to access the microphone.
- Audio recording is supported in the environment in which the form is running.
- The recording was completed rather than canceled.

### The Server Request Fails

Check that:

- The shared Gemini configuration has been installed.
- The `GeminiMedia` request template exists in Other Account Settings.
- The Gemini API key is valid.
- The device has internet connectivity.
- The configured Gemini model is available.
- The configured model supports the audio format being supplied.
- The request has not exceeded applicable service limits.

For additional troubleshooting information, see the [shared Gemini integration documentation](../../shared/gemini/README.md).

### Text Requests Work but Audio Requests Fail

Verify that:

- The application is calling `GeminiMedia`, not `GeminiText`.
- `recordAudio()` returned a completed recording.
- The `ainfo.base64` property contains audio data.
- The `ainfo.mimeType` property contains a valid audio MIME type.
- The arguments are passed to the request template in the correct order.
- The configured Gemini model supports audio input.

Try making a shorter recording to help determine whether request size is contributing to the problem.

Base64 encoding increases the size of binary audio data by approximately 33 percent. Longer recordings may therefore result in substantially larger API requests.

### Gemini Returns a Model Not Found Error

Google periodically updates and retires AI models.

If the configured model is no longer available, update the model name in the server request template to an available Gemini model that supports audio input.

The model is configured in Other Account Settings, so changing to a compatible model does not require modifying the form definition or its TPL code.

### The AI Returns Unexpected Results

AI-generated results depend on the quality of the audio recording, the instructions supplied in the prompt, and the capabilities of the selected model.

Try:

- Speaking clearly.
- Reducing background noise.
- Identifying the vehicle or inspection item explicitly.
- Providing more specific observations.
- Recording shorter descriptions.
- Avoiding ambiguous or contradictory statements.

You can also modify the prompt to provide more specific inspection criteria.

### Some Fields Are Not Populated

The application intentionally leaves fields unchanged when the corresponding information was not provided.

If a field you expected to be populated remains unchanged, check whether the recording clearly described that inspection item.

If you have modified the form or TPL code, also verify that:

- The property names in the AI prompt match those expected by the TPL code.
- The form field names are correct.
- The returned button-list values match the available choices exactly.
- The returned numeric values satisfy the application's validation rules.

### Inspection Notes Contain Duplicate or Contradictory Information

The example appends new inspection notes to existing notes.

It does not automatically consolidate, deduplicate, or reconcile observations from multiple recordings.

Review and edit the Inspection Notes field before submitting the inspection.

Developers can implement more sophisticated note-management behavior if required by their applications.

## Adapting This Example

The Speech to Fields technique is not specific to vehicle inspections.

It can be reused in other TransForm applications by changing the prompt, the expected JSON response, and the destination form fields.

Potential applications include:

- Manufacturing quality inspections.
- Equipment maintenance inspections.
- Field service reports.
- Facility maintenance inspections.
- Construction site inspections.
- Safety observations.
- Inventory and asset inspections.
- Delivery exception reports.
- Customer service reports.
- Agricultural field observations.
- Property condition assessments.
- Incident reporting.

For example, a maintenance technician might describe the condition of a piece of equipment:

> Compressor number 17 is running at 125 PSI. The operating temperature is 185 degrees. There is an unusual vibration near the motor, and the air filter needs replacement.

An appropriately designed TransForm application could extract the equipment identifier, operating pressure, temperature, equipment condition, and maintenance observations into individual form fields.

To adapt this example, you would typically:

1. Create or modify a form to contain the appropriate fields.
2. Add an action button to initiate audio recording.
3. Modify the TPL prompt to describe the information to be collected.
4. Define the JSON properties that Gemini should return.
5. Specify the expected data types and permitted values.
6. Define how missing or uncertain information should be handled.
7. Update the TPL code that validates the response.
8. Assign the returned values to the appropriate form fields.
9. Determine whether subsequent recordings should replace, preserve, or append existing information.

The underlying `GeminiMedia` request template can remain unchanged.

The same general approach can also be used with other AI services that support audio input and structured responses.

## Speech to Text vs. Speech to Fields

Traditional speech-to-text functionality converts spoken words into written text.

Speech to Fields takes this a step further by interpreting the spoken information and distributing it across the appropriate fields in a structured data collection application.

| Capability | Speech to Text | Speech to Fields |
|---|---|---|
| Convert spoken observations into text | Yes | Yes, when requested |
| Interpret the meaning of observations | Not inherently | Yes |
| Extract individual data values | Not inherently | Yes |
| Populate multiple form fields | Not inherently | Yes |
| Map observations to predefined choices | Not inherently | Yes |
| Convert spoken numbers into numeric values | May produce numeric text | Can populate numeric fields |
| Update selected fields from subsequent recordings | Not inherently | Yes |
| Produce structured application data | Requires additional processing | Yes |

For example, traditional speech-to-text might produce the following sentence:

> The fuel tank is three-quarters full, the mileage is 68,450, and the left front tire is badly worn.

Speech to Fields interprets the sentence and populates three separate form fields:

- Fuel Level: 3/4
- Mileage: 68450
- Left Front Tire: Fail

The original observation may also be summarized in an inspection notes field.

This makes the information immediately useful for reporting, filtering, dashboards, business rules, and automated workflows.

## Security and Data Privacy

The Gemini API key is stored as a server-side constant in Other Account Settings rather than embedded in the form's TPL code.

Never include an actual API key in a public GitHub repository, shared source code, or publicly distributed example.

Audio recordings and any accompanying information supplied to Gemini are transmitted to an external AI service for processing.

Recordings may contain confidential business information, personal information, background conversations, or other sensitive information.

Before using this approach with production data, organizations should review applicable privacy, confidentiality, regulatory, consent, and data-handling requirements.

Organizations should also consider appropriate controls for managing API access, usage, recording duration, and costs.

## Important Limitations

This example is intended to demonstrate AI integration with Alpha TransForm.

It is not a certified vehicle inspection system.

AI-generated interpretations may be inaccurate, incomplete, or inconsistent, even when similar observations are supplied more than once.

The accuracy of the results may be affected by background noise, microphone quality, pronunciation, accents, ambiguous descriptions, and the capabilities of the selected AI model.

The application relies on the AI model to interpret spoken observations correctly. Although the TPL code validates certain returned values, it cannot independently verify that those values accurately represent the inspector's observations.

The application also does not independently determine whether an observed vehicle condition meets a particular regulatory, manufacturer, or organizational inspection standard.

All AI-generated results should be reviewed by the inspector before the form is submitted.

AI-generated inspection results should not be used as the sole basis for consequential safety or regulatory decisions.

## Tested Configuration

| Component | Configuration |
|---|---|
| Platform | Alpha TransForm |
| Programming Language | TPL |
| AI Provider | Google Gemini |
| API | Gemini Developer API |
| API Method | generateContent |
| Model | gemini-3.5-flash-lite |
| Request Mechanism | ajaxSendRequestFromServer() |
| Request Template | GeminiMedia |
| Authentication | API key stored in Other Account Settings |
| Audio Recording | recordAudio() |
| Tested Audio MIME Type | audio/mp4 |
| Audio Interpretation | Successfully demonstrated |
| Structured JSON Parsing | Successfully demonstrated |
| Automatic Form Field Population | Successfully demonstrated |
| Multiple Recordings | Successfully demonstrated |
| Preservation of Existing Field Values | Successfully demonstrated |
| Appending Inspection Notes | Successfully demonstrated |

Successful audio recording, AI interpretation, structured JSON parsing, and automatic form field population were demonstrated in December 2026.

## Additional Resources

### Alpha TransForm

- [Alpha TransForm](https://www.alphasoftware.com/alpha-transform-overview)
- [Alpha TransForm Documentation](https://documentation.alphasoftware.com/TransFormDocumentation/)
- [TransForm Programming Language Reference](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Programming%20Language/index.xml)
- [Other Account Settings](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Central/Home/OtherAccountSettings.xml)

### Google Gemini

- [Google Gemini API Documentation](https://ai.google.dev/gemini-api/docs)
- [Gemini Models](https://ai.google.dev/gemini-api/docs/models)
- [Gemini Audio Understanding](https://ai.google.dev/gemini-api/docs/audio)
- [Gemini API Keys](https://ai.google.dev/gemini-api/docs/api-key)
- [Google AI Studio](https://aistudio.google.com/)

### Shared Integration Resources

- [Shared Gemini Integration](../../shared/gemini/README.md)

### Related Examples

- [AI-Powered Weld Inspection with Alpha TransForm](../ai-weld-inspection/README.md)

---

Copyright © 2026 Alpha Software Corporation.
