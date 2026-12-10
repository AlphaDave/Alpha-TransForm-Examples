# AI-Powered Speech to Fields with Alpha TransForm

This example demonstrates how to integrate artificial intelligence into an Alpha TransForm application using the TransForm Programming Language (TPL) and the Google Gemini API to automatically populate form fields from spoken observations.

Instead of manually entering information into individual fields, an inspector presses **Start Dictation** and describes the condition of a vehicle in natural language. Gemini interprets the audio recording and returns structured data. TPL then populates the appropriate text, numeric, and button-list fields.

Unlike conventional speech-to-text, Speech to Fields interprets the meaning of spoken observations rather than simply producing a transcript. Inspectors can make multiple recordings, add observations, and correct previously entered values without clearing unrelated fields. New inspection notes are appended to existing notes.

The example also demonstrates **multilingual data collection**. Spanish-speaking inspectors can describe observations in Spanish while populating the same English-language form. In testing, Spanish observations were correctly mapped to structured field values, and free-form inspection notes were translated into English, without any changes to the TPL code.

A complete form definition is provided. No manual field creation or TPL programming is required to install the example.

## What You Will Learn

- Execute TPL from an action button.
- Record audio using `recordAudio()` and work with Base64 data and MIME types.
- Configure reusable server-side API requests and call them using `ajaxSendRequestFromServer()`.
- Construct AI prompts that request structured JSON rather than a transcript.
- Interpret multilingual spoken observations and collect standardized data.
- Parse nested JSON responses using `JSONparse()` and remove common Markdown code fences.
- Validate response structures, numeric values, and button-list choices.
- Populate form fields, preserve existing values, and append notes.
- Display progress messages and handle request errors using early returns.

## Files in This Directory

| File | Description |
|---|---|
| `README.md` | Installation, usage, and technical explanation. |
| [form-definition.json](form-definition.json) | Complete form definition, including custom TPL code. |
| [SpeechToFields.tpl](SpeechToFields.tpl) | Standalone TPL source for reference and study. |
| [sample-prompts.md](sample-prompts.md) | Sample dictation scripts and suggested tests. |

The reusable Gemini request templates are in [shared/gemini](../../shared/gemini/).

## Prerequisites

- An Alpha TransForm account and permission to create and edit form types.
- Permission to modify Other Account Settings, or assistance from an account administrator.
- A Google Gemini API key, available from [Google AI Studio](https://aistudio.google.com/apikey).
- A device with a microphone and support for TransForm audio recording.
- Microphone permission for the Form Filler and internet connectivity for AI analysis.

Google API charges may apply depending on your account and usage.

## Installation

### Step 1: Configure the Gemini API

Follow the instructions in the [shared Gemini integration README](../../shared/gemini/README.md).

The shared configuration includes `GeminiText` for text requests and `GeminiMedia` for media accompanied by text instructions. This example uses `GeminiMedia` for audio; the [AI Weld Inspection example](../ai-weld-inspection/README.md) uses the same template for photographs.

The shared templates only need to be installed once per account. If you have already installed the current configuration containing `GeminiMedia`, you can skip this step.

### Step 2: Create a New Form Type

1. Sign in to TransForm Central and select the **Design** tab.
2. Create a new blank form type.
3. In Form Properties, expand **Advanced Features**.
4. Click **Edit Entire Definition As Raw JSON**.

This opens the Form JSON Properties screen. Select the option for the entire definition, not the option to edit only the commands as raw JSON.

### Step 3: Import the Form Definition

1. Open [form-definition.json](form-definition.json) and copy its entire contents.
2. Return to the Form JSON Properties screen.
3. Select and replace all existing JSON with the copied definition.
4. Click **Save**.

The definition includes the form properties, all fields and button-list choices, the Start Dictation action button, the Submit Inspection Report button, and the complete TPL code. You do not need to create fields, enable custom code manually, or paste anything into the TPL editor.

### Step 4: Save the Form Type to the Server

Save the form type changes using the save option above the Form Types list. Refresh the form definitions in the TransForm Form Filler if necessary.

## Running the Example

1. Open the TransForm Form Filler and create a new Speech to Fields form instance.
2. Press **Start Dictation**.
3. Describe the vehicle in your own words and complete the recording.
4. Wait for the analysis to finish.
5. Review the populated fields.
6. Make additional recordings or manually edit the results as needed.
7. Press **Submit Inspection Report** when the inspection is complete.

You do not need to speak in field order, read field labels aloud, or use the exact wording of button-list choices.

## Example Dictation

> Vehicle ABC123 has 68,450 miles on it. The fuel tank is three-quarters full. The left front tire is badly worn. The other three tires are in good condition. The oil warning light is on.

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
| Inspection Notes | Summary of reported problems |

Gemini interprets a badly worn tire as a failed inspection item. Unmentioned lights are left unchanged rather than assumed to pass.

### Adding More Information

> The headlights are working properly, but the brake lights are not working.

The headlights should be set to Pass and brake lights to Fail. Other fields remain unchanged and any new notes are appended.

### Correcting Information

> Correction. The vehicle mileage is actually 68,540.

The mileage should be updated to 68540 without clearing other results.

See [sample-prompts.md](sample-prompts.md) for additional tests. AI-generated results may vary.

## Multilingual Data Collection

Speech to Fields allows employees to speak in their preferred language while collecting data in a common format. This is particularly useful for manufacturing, construction, agriculture, field service, and other industries with multilingual workforces.

The same English-language form, field names, permitted choices, and TPL code can be used for Spanish dictation. No separate translation service or Spanish-specific form was required in testing.

### Example: Structured Data from Spanish Speech

Try this Spanish-language inspection:

> El vehículo ABC123 tiene 68450 millas. El tanque está lleno a tres cuartos. La llanta delantera izquierda está muy desgastada. Las otras tres llantas están en buen estado. La luz de advertencia del aceite está encendida.

The expected structured results are the same as for the English example: ABC123, 68450, 3/4, Fail for the left front tire, Pass for the other three tires, and On for the oil warning light. Unmentioned fields should remain unchanged.

### Example: Automatic Translation of Inspection Notes

Try recording:

> La bocina del vehículo no funciona.

This means that the vehicle's horn is not working. There is no dedicated horn field in the form, so the observation belongs in Inspection Notes.

In testing, Gemini returned the observation in English. An illustrative result is:

> The vehicle's horn is not working.

The exact wording may vary. Existing notes are preserved and the new observation is appended.

### Why This Matters

- Employees can describe observations in a language they are comfortable speaking.
- Organizations can maintain a common form definition and standardized inspection values.
- Supervisors can review structured results and translated notes in a common language.
- Dashboards, reports, exports, and workflows can use consistent field values regardless of the language spoken.

Spanish input, structured field population, and translation of Spanish notes into English have been successfully demonstrated. Other languages and mixed-language recordings should be tested before deployment.

The current prompt is written in English and specifies English button-list values, but does not explicitly require English free-form notes. For production applications requiring consistent English notes, consider adding an instruction such as:

```text
prompt = prompt & "Return inspectionNotes in English, regardless of the language spoken. "
```

This is an optional adaptation, not a change to the supplied tested code. Translation accuracy and output-language consistency should be reviewed.

## How It Works

1. The action button invokes the TPL event handler.
2. `recordAudio()` captures speech and returns audio data and its MIME type.
3. TPL constructs a prompt describing the expected inspection properties and permitted values.
4. `ajaxSendRequestFromServer()` sends the prompt and audio through the shared `GeminiMedia` template.
5. Gemini interprets the audio and returns generated text containing structured JSON.
6. TPL validates the outer response, extracts the generated text, removes common Markdown fences, and parses the inner JSON.
7. Valid returned values are assigned to form fields; unmentioned values are preserved and new notes are appended.
8. The inspector reviews the results before submitting.

## Understanding the Form Design

The following fields are already included in the supplied definition.

| Field Label | Field Name | Type | Permitted Values |
|---|---|---|---|
| Vehicle ID | `vehicleId` | Text | Vehicle identifier |
| Mileage | `mileage` | Number | Nonnegative number |
| Fuel Level | `fuelLevel` | Button List | Empty, 1/4, 1/2, 3/4, Full |
| Left Front Tire | `leftFrontTire` | Button List | Pass, Fail, N/A |
| Right Front Tire | `rightFrontTire` | Button List | Pass, Fail, N/A |
| Left Rear Tire | `leftRearTire` | Button List | Pass, Fail, N/A |
| Right Rear Tire | `rightRearTire` | Button List | Pass, Fail, N/A |
| Headlights | `headlights` | Button List | Pass, Fail, N/A |
| Brake Lights | `brakeLights` | Button List | Pass, Fail, N/A |
| Oil Warning Light | `oilWarningLight` | Button List | On, Off |
| Inspection Notes | `inspectionNotes` | Text | Additional observations |

The action button has the label **Start Dictation** and action name `SpeechToFields`. Custom code is enabled in the supplied form definition.

The corresponding event handler is:

```text
ON *button_SpeechToFields
    ' Custom code goes here
ENDON
```

Use the exact action name and capitalization. Avoid spaces and underscores in action names for this example.

## Understanding the TPL Code

The complete source is embedded in the form definition and provided separately in [SpeechToFields.tpl](SpeechToFields.tpl). The following excerpts explain the principal techniques. To examine the code in TransForm Central, select the form and use the custom code editor under Advanced Features.

### Recording Audio

```text
ainfo = recordAudio("Describe the condition of the vehicle")

IF ainfo.state != "recorded"
    return
ENDIF

IF !ainfo.base64
    msgShowBasic("No Audio", "No audio data was recorded. Please try again.")
    return
ENDIF

IF !ainfo.mimeType
    msgShowBasic("Audio Error", "The audio format could not be determined.")
    return
ENDIF
```

The returned object provides `state`, `mimeType`, and `base64`. Canceling the recording exits the handler without making an API request or changing fields.

### Working with Base64 Audio

Base64 represents binary audio as text so it can be included in a JSON API request. The tested MIME type was `audio/mp4`. Unlike the image data URL used in the Weld Inspection example, the audio recording supplies the MIME type and Base64 data separately. The code uses the returned MIME type rather than assuming a fixed format.

### Constructing the AI Prompt

```text
prompt = "You are a vehicle inspection assistant. "
prompt = prompt & "Listen to the audio recording and extract the vehicle inspection information. "
prompt = prompt & "Return only a valid JSON object with the following properties: "
prompt = prompt & "vehicleId, mileage, fuelLevel, leftFrontTire, rightFrontTire, leftRearTire, rightRearTire, headlights, brakeLights, oilWarningLight, inspectionNotes. "
```

The remaining prompt instructions specify case-sensitive property names, a string vehicle ID, numeric mileage without commas, the exact permitted button-list choices, and notes summarizing reported problems or observations.

```text
prompt = prompt & "Use null for information that was not provided. "
prompt = prompt & "Never assume an inspection item passes if it was not mentioned. "
prompt = prompt & "All choice values must match the specified spelling and capitalization exactly. "
prompt = prompt & "Do not include markdown, code fences, or explanatory text."
```

Returning `null` for unmentioned properties allows multiple recordings to contribute to one inspection. The prompt is defined in TPL so the same server-side template can serve many different applications.

### Natural Language Interpretation

| Spoken Observation | Expected Structured Value |
|---|---|
| The tank is about half full. | `fuelLevel`: `"1/2"` |
| The left front tire is flat. | `leftFrontTire`: `"Fail"` |
| All four tires look good. | All four tire fields: `"Pass"` |
| The brake lights aren't working. | `brakeLights`: `"Fail"` |
| The oil warning light is illuminated. | `oilWarningLight`: `"On"` |
| The vehicle has sixty-eight thousand miles. | `mileage`: `68000` |
| El tanque está lleno. | `fuelLevel`: `"Full"` |

These are illustrative mappings, not guaranteed classifications. Production inspection criteria should be defined explicitly.

### Calling Gemini and Displaying Progress

```text
msgShowProgress("Speech to Fields", "Analyzing your recording...")

r = ajaxSendRequestFromServer("GeminiMedia", prompt, ainfo.mimeType, ainfo.base64)

msgHideProgress()
```

The first argument identifies the server-side request template. The three template arguments are the text prompt, audio MIME type, and Base64 audio data, in that order.

The API endpoint, model, request body, and authentication are configured in Other Account Settings. The API key is supplied by the server, not embedded in TPL. See the [shared Gemini documentation](../../shared/gemini/README.md).

The progress message is dismissed when the request returns, before subsequent error checks and field updates.

### Checking Request Errors

```text
IF r.error
    msgShowBasic("Request Error", r.error)
    return
ENDIF

IF r.status != 200
    msgShowBasic("Gemini API Error", r.responseText)
    return
ENDIF

IF !r.responseText
    msgShowBasic("Empty Response", "Gemini did not return a response.")
    return
ENDIF
```

These checks prevent processing unsuccessful or empty responses.

### Parsing and Validating the Response

Gemini returns an outer JSON response containing generated text and metadata. The generated text itself contains another JSON object, so two levels of parsing are required.

```text
response = JSONparse(r.responseText)
```

The complete code checks the response using `isObj()`, `isDefined()`, `isArray()`, and `len()`. It validates the first candidate, content object, parts array, and first part before accessing generated text. For example:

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

The generated text is obtained from the first part of the first candidate. The equivalent direct expression is `response.candidates[0].content.parts[0].text`, but the supplied code validates intermediate objects first.

### Removing Markdown Code Fences

AI models sometimes surround JSON with three backticks, optionally followed by the language identifier `json`, even when instructed to return plain JSON. These characters are not part of the JSON object.

The supplied TPL uses `substring()` and `len()` to remove common opening and closing fences before parsing the generated text.

```text
result = JSONparse(resultText)

IF !isObj(result)
    msgShowBasic("Invalid Inspection Data", "Gemini did not return a valid inspection object. Please try again.")
    return
ENDIF
```

The shared template does not enforce a JSON response schema at the API level. The prompt and TPL validation are responsible for the expected structure. Unusual formatting, malformed JSON, or other response structures may require additional handling in production.

### Populating Text and Numeric Fields

TPL uses the `#` prefix to reference form fields.

```text
IF isDefined(result.vehicleId)
    IF result.vehicleId != null
        #vehicleId = result.vehicleId
    ENDIF
ENDIF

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

Mileage is checked for a numeric, nonnegative value. Concatenating an empty string converts it to a string for assignment. Null values leave the existing fields unchanged.

### Populating Button-List Fields

The application checks the AI-generated values against the available choices before assigning them.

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

The same technique is used for tires, headlights, brake lights, and the oil warning light. For example:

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

Null or unmatched choices do not trigger assignments. The explicit checks also ensure standardized choices when the inspector speaks Spanish.

### Preserving Previously Entered Information

The application does not clear the form before applying a new recording. The prompt requests null for missing observations, and TPL assigns only appropriate returned values. This allows users to combine manual entry and dictation, or to correct an existing value without disturbing unrelated fields.

The current request sends the recording and prompt, not the previous inspection history. Preservation is performed by TPL on the form itself.

### Appending Inspection Notes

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

If notes already exist, new observations are appended with a semicolon and space. Otherwise, the new notes become the initial value. The code does not deduplicate or reconcile contradictory notes; the inspector should edit them when necessary.

### Reviewing the Results

```text
msgShowBasic("Inspection Updated", "Please review the populated fields before submitting your inspection.")
```

The application does not automatically submit the report. Structured form values can be stored, searched, exported, analyzed in dashboards, and used in workflows after review.

### Error Handling

The example checks for canceled recordings, missing audio or MIME types, request errors, unsuccessful HTTP status, empty responses, missing candidate or content structures, absent generated text, invalid result objects, invalid mileage, and unmatched button-list values. Early returns simplify the handler. Additional exception handling, retries, schema validation, and request-size controls may be needed in production.

## Example AI Responses

An illustrative generated JSON object for the initial inspection is:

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

A subsequent recording about the lights might return:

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

Only the lights and notes are updated. A Spanish recording of the horn observation could similarly return null for every structured inspection property and an English note describing the horn problem.

## Suggested Tests

| Test | Expected Behavior |
|---|---|
| Complete vehicle inspection | Multiple fields populated |
| Fuel level only | Fuel level updated; unrelated fields preserved |
| All four tires in one sentence | Appropriate tire choices populated |
| Subsequent observations | Relevant fields updated and notes appended |
| Correct mileage | Mileage updated without clearing other fields |
| Oil leak or horn problem | Additional notes appended |
| Manual entry followed by dictation | Unrelated manually entered values preserved |
| Explicit N/A | Corresponding button-list value set to N/A |
| Spanish inspection | Standardized English-language field values populated |
| Spanish horn observation | English inspection note, with other fields unchanged |
| Mixed English and Spanish | Suggested additional test; verify results and note language |
| Cancel recording | No request or field changes |
| Invalid API key | Request or API error displayed |
| No internet connectivity | Error displayed if the request returns an error |
| Noisy recording | Review potentially less accurate results |

These are suggested tests, not guarantees that every case has been independently verified. See [sample-prompts.md](sample-prompts.md) for additional scripts.

## Troubleshooting

### The Form Does Not Appear

Check that the raw JSON and form type were saved to the server, the Form Filler definitions were refreshed, and the correct account and permissions are being used.

### The Imported Form Is Missing Fields or Code

Use **Edit Entire Definition As Raw JSON**, not the commands-only editor. Replace all existing JSON with the entire supplied definition.

### The Start Dictation Button Does Nothing

Check that custom code is enabled, the action name is exactly `SpeechToFields`, the corresponding handler is present, and the latest form definition has been saved and refreshed.

### Audio Recording Does Not Work

Check microphone availability, device permissions, audio recording support, and whether the recording was completed rather than canceled.

### The Server Request Fails

Check that `GeminiMedia` exists in Other Account Settings, the API key is valid, connectivity is available, and the configured model supports audio input. Check applicable service limits and see the [shared integration documentation](../../shared/gemini/README.md).

### Text Requests Work but Audio Requests Fail

Verify that the code calls `GeminiMedia`, not `GeminiText`, and that `ainfo.base64` and `ainfo.mimeType` contain valid values passed in the correct order. Try a shorter recording. Base64 increases binary data size by approximately 33 percent.

### Gemini Returns a Model Not Found Error

Google periodically updates and retires models. Update the server-side template to an available compatible model that supports audio input. A compatible model change need not require a change to the form code.

### AI Results Are Unexpected or Fields Are Missing

Speak clearly, reduce background noise, identify inspection items explicitly, and avoid ambiguous statements. Check that the prompt property names, form field names, permitted choices, and validation rules agree. Unmentioned fields are intentionally preserved.

### Inspection Notes Are Returned in an Unexpected Language

English notes from Spanish input were demonstrated, but the supplied prompt does not explicitly enforce an output language. If consistent output is required, add an explicit language instruction and test it with representative recordings. Review translated observations for accuracy.

### Notes Contain Duplicate or Contradictory Information

New notes are appended, not intelligently merged. Review and edit them before submission.

## Adapting This Example

Speech to Fields can be used for manufacturing quality inspections, equipment maintenance, field service, construction, safety observations, inventory, deliveries, agriculture, and incident reporting.

For example:

> Compressor number 17 is running at 125 PSI. The operating temperature is 185 degrees. There is an unusual vibration near the motor, and the air filter needs replacement.

An appropriately designed form could extract the equipment identifier, pressure, temperature, condition, and maintenance observations. Define units and inspection criteria explicitly where necessary.

To adapt the example:

1. Create the appropriate form fields and an action button.
2. Modify the prompt to describe the information, JSON properties, types, and permitted values.
3. Define how missing or uncertain observations and output languages should be handled.
4. Update response validation and field assignments.
5. Decide whether subsequent recordings should replace, preserve, or append existing information.
6. Test representative recordings, languages, and failure conditions.

The underlying `GeminiMedia` request template can remain unchanged for compatible audio requests. The general approach can also be adapted to other AI services supporting audio and structured responses.

## Speech to Text vs. Speech to Fields

| Capability | Conventional Speech to Text | Speech to Fields |
|---|---|---|
| Convert speech to written text | Yes | Can generate text where needed |
| Interpret observations | Not inherently | Yes |
| Extract individual values | Requires additional processing | Yes |
| Populate multiple fields | Requires additional processing | Yes |
| Map observations to predefined choices | Requires additional processing | Yes |
| Preserve unrelated fields during subsequent dictation | Not inherently | Yes |
| Standardize data across spoken languages | Requires additional processing | Demonstrated with Spanish |
| Translate free-form notes | Requires translation capability | Spanish to English demonstrated |

Rather than storing a transcript such as “The fuel tank is three-quarters full, the mileage is 68,450, and the left front tire is badly worn,” Speech to Fields populates Fuel Level, Mileage, and Left Front Tire separately. The observation may also be summarized in notes. The resulting data is immediately useful for filtering, reporting, business rules, and workflows.

## Security and Data Privacy

The API key is stored as a server-side constant in Other Account Settings. Never include an actual API key in public source code or a GitHub repository.

Audio and accompanying instructions are transmitted to an external AI service. Recordings may contain confidential information, personal information, or background conversations. Review applicable privacy, consent, regulatory, confidentiality, retention, and data-handling requirements before using production data. Consider controls for API access, usage, recording duration, and costs.

## Important Limitations

This is a demonstration of AI integration, not a certified vehicle inspection system. AI-generated results and translations may be inaccurate, incomplete, or inconsistent. Audio quality, accents, noise, ambiguous descriptions, and model capabilities may affect results.

The application validates certain returned values but cannot independently verify their factual accuracy or determine whether a condition meets a regulatory, manufacturer, or organizational inspection standard. It does not guarantee English notes for every recording or support for every language.

Inspectors must review and correct results before submission. AI-generated results should not be the sole basis for consequential safety or regulatory decisions.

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
| Authentication | API key in Other Account Settings |
| Audio Recording | recordAudio() |
| Tested MIME Type | audio/mp4 |
| Spoken Input Languages | English and Spanish |
| Structured Field Population | Successfully demonstrated |
| Multiple Recordings and Preservation of Values | Successfully demonstrated |
| Appending Inspection Notes | Successfully demonstrated |
| Spanish-to-English Inspection Notes | Successfully demonstrated |

The working example and Spanish-language capabilities were demonstrated in December 2026. Other languages, mixed-language recordings, and all possible error conditions have not been verified.

## Additional Resources

### Alpha TransForm

- [Alpha TransForm](https://www.alphasoftware.com/alpha-transform-overview)
- [Alpha TransForm Documentation](https://documentation.alphasoftware.com/TransFormDocumentation/)
- [TransForm Programming Language Reference](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Programming%20Language/index.xml)
- [Other Account Settings](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Central/Home/OtherAccountSettings.xml)

### Google Gemini

- [Gemini API Documentation](https://ai.google.dev/gemini-api/docs)
- [Gemini Models](https://ai.google.dev/gemini-api/docs/models)
- [Gemini Audio Understanding](https://ai.google.dev/gemini-api/docs/audio)
- [Gemini API Keys](https://ai.google.dev/gemini-api/docs/api-key)
- [Google AI Studio](https://aistudio.google.com/)

### Related Examples and Shared Resources

- [Shared Gemini Integration](../../shared/gemini/README.md)
- [AI-Powered Weld Inspection](../ai-weld-inspection/README.md)

---

Copyright © 2026 Alpha Software Corporation.
