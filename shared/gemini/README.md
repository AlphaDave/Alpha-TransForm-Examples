
# Google Gemini Integration for Alpha TransForm

This directory contains reusable server-side API request templates for integrating Google Gemini with Alpha TransForm using the TransForm Programming Language (TPL).

These templates allow developers to incorporate artificial intelligence into their TransForm applications without developing a separate server application or middleware.

The templates are designed to be application-independent. Once configured in a TransForm account, they can be used by multiple form types and TPL applications.

## Supported Capabilities

The supplied configuration includes two request templates:

| Template | Purpose |
|---|---|
| `GeminiText` | Send text prompts to Gemini and receive generated responses. |
| `GeminiMedia` | Send Base64-encoded media, such as a photograph or audio recording, with accompanying text instructions to Gemini for analysis. |

These templates can be used for applications such as:

- Visual quality inspections.
- Equipment condition assessments.
- Intelligent interpretation of spoken or written observations.
- Extracting structured information from unstructured text.
- Image classification.
- Reading equipment nameplates and product labels.
- Extracting information from photographed documents.
- Generating summaries and recommendations.
- Conversational data collection.

## Prerequisites

To use these templates, you will need:

- An Alpha TransForm account.
- Permission to modify Other Account Settings in TransForm Central.
- Permission to create or edit form types that use custom TPL code.
- A Google Gemini API key.
- Internet connectivity when making API requests.

## Obtaining a Gemini API Key

1. Visit [Google AI Studio](https://aistudio.google.com/).
2. Sign in using your Google account.
3. Navigate to the API Keys section.
4. Create an API key or select an existing key.

You can access the API key management page directly at:

https://aistudio.google.com/apikey

Google may impose usage limits or charge for API requests depending on your account configuration, selected model, and usage.

## Installation

The `account-settings.json` file in this directory contains the configuration for both the `GeminiText` and `GeminiMedia` request templates.

To install the templates:

1. Sign in to TransForm Central.
2. Open Other Account Settings from the Home screen.
3. Open the supplied `account-settings.json` file.
4. Locate the `GeminiAPIKey` constant.
5. Replace `YOUR_API_KEY_HERE` with your actual Gemini API key.
6. Merge the configuration into your existing account settings.
7. Save your changes.

If your account already contains server request templates, constants, or other settings, preserve those settings when adding the Gemini configuration.

You only need to install these templates once per TransForm account. Multiple form types can use the same templates.

## Architecture

The integration uses the TPL function `ajaxSendRequestFromServer()` to make requests to the Gemini API through the TransForm server.

The general process is:

1. TPL collects the information to be processed.
2. TPL constructs a prompt containing instructions for Gemini.
3. TPL calls a named server request template.
4. The TransForm server constructs the HTTP request and supplies the API key.
5. Gemini processes the request and returns a JSON response.
6. The TransForm server returns the response to TPL.
7. TPL parses the response and uses the results in the application.

This approach separates the API configuration from the application logic.

The endpoint, model, authentication credentials, HTTP headers, and request body structure are defined in the account settings rather than in each individual form's TPL code.

## Gemini Model

The supplied templates use the Google Gemini Developer API with the following model:

`gemini-3.5-flash-lite`

The API endpoint is:

```text
https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent
```

Text, image, and audio requests have been successfully tested using this model and endpoint.

Google periodically introduces new models and retires older models. If the configured model becomes unavailable, update the endpoint in the request templates to use an available compatible model.

When changing models, verify that the replacement supports the input types required by your application.

## Request Template: GeminiText

The `GeminiText` template accepts a text prompt and returns a response from Gemini.

### Arguments

| Argument | Description |
|---|---|
| 1 | Text prompt containing instructions and any data to be processed. |

### Basic Usage

The following TPL code sends a simple question to Gemini and displays the complete API response:

```text
r = ajaxSendRequestFromServer("GeminiText", "What is the capital of France?")

if r.error
    msgShowWarning("Request Error", r.error)
    return
endif

msgShowWarning("Gemini Response", r.responseText)
```

This is a useful initial test after installing the request templates.

If the integration is configured correctly, Gemini should return a JSON response containing an answer identifying Paris as the capital of France.

### Example Applications

The text request template can be used to:

- Summarize inspection notes.
- Classify descriptions of equipment problems.
- Extract individual values from a paragraph of text.
- Interpret transcribed speech.
- Generate follow-up questions.
- Translate text.
- Reformat information into a predefined structure.
- Generate recommendations based on collected data.

The template does not need to be modified for each application. The desired behavior is controlled by the prompt supplied from TPL.

## Request Template: GeminiMedia

The `GeminiMedia` template accepts a text prompt and Base64-encoded media, such as an image or audio recording.

The prompt tells Gemini what to analyze in the supplied media and how to format its response.

### Arguments

| Argument | Description |
|---|---|
| 1 | Text prompt containing instructions for Gemini. |
| 2 | Media MIME type, such as `image/jpeg`, `image/png`, or `audio/mp4`. |
| 3 | Base64-encoded media data, without the data URL prefix. |

### Preparing an Image

TPL provides the `imageAsBase64()` function for converting photographs into Base64 data URLs.

For example, if a form contains a photo field named `WeldPhoto`:

```text
photoData = imageAsBase64(#WeldPhoto)
```

The resulting string includes both the image MIME type and the encoded image data.

A JPEG image might produce a string beginning with:

```text
data:image/jpeg;base64,/9j/4AAQSkZJRg...
```

A PNG image might produce a string beginning with:

```text
data:image/png;base64,iVBORw0KGgo...
```

Gemini requires the MIME type and the Base64 data to be supplied separately.

The following TPL code extracts these values:

```text
semicolonPos = indexOf(photoData, ";")
commaPos = indexOf(photoData, ",")

mimeType = substring(photoData, 5, semicolonPos)
base64Data = substring(photoData, commaPos + 1)
```

Extracting the MIME type dynamically avoids having to assume that every photograph is a JPEG.

### Sending the Image to Gemini

Once the image has been prepared, call the `GeminiMedia` request template:

```text
prompt = "Describe what you see in this photograph."

r = ajaxSendRequestFromServer("GeminiMedia", prompt, mimeType, base64Data)

if r.error
    msgShowWarning("Request Error", r.error)
    return
endif

msgShowWarning("Gemini Response", r.responseText)
```

The same request template can be used to perform different types of image analysis simply by changing the prompt.

For a complete working implementation, see the [AI-Powered Weld Inspection example](../../examples/ai-weld-inspection/README.md).

### Recording and Sending Audio to Gemini

The same `GeminiMedia` template can process audio directly, without a separate transcription service or changes to the request body.

TPL provides the `recordAudio()` function to capture audio on the device. The returned object includes the recording state, MIME type, and Base64-encoded audio data.

```text
ainfo = recordAudio("Describe the condition of the vehicle")

IF ainfo.state == "recorded"
    prompt = "Transcribe this audio recording. Return only the spoken text."

    msgShowProgress("Speech to Fields", "Processing your recording...")
    r = ajaxSendRequestFromServer("GeminiMedia", prompt, ainfo.mimeType, ainfo.base64)
    msgHideProgress()

    IF r.error
        msgShowBasic("Request Error", r.error)
    ELSE
        msgShowBasic("Gemini Response", r.responseText)
    ENDIF
ENDIF
```

Unlike `imageAsBase64()`, `recordAudio()` provides the MIME type and Base64 data separately, so no data URL parsing is required. Audio recorded as `audio/mp4` has been successfully tested.

The prompt can also ask Gemini to interpret spoken observations and return structured JSON instead of a transcription. The Speech to Fields example uses this approach to populate text, numeric, and button list fields, preserve unmentioned values, and append inspection notes across multiple recordings.

For a complete working implementation, see the [Speech to Fields example](../../examples/ai-speech-to-fields/README.md).

## Understanding the API Response

Both request templates return the standard response object produced by `ajaxSendRequestFromServer()`.

The object includes the following properties:

| Property | Description |
|---|---|
| `error` | Information about a request error, if one occurred. |
| `status` | HTTP response status. |
| `timeout` | Information indicating whether the request timed out. |
| `responseText` | Response body returned by the external service. |

The Gemini API returns a JSON object containing the generated response and additional metadata.

A simplified example is shown below:

```json
{
    "candidates": [
        {
            "content": {
                "parts": [
                    {
                        "text": "The capital of France is Paris."
                    }
                ],
                "role": "model"
            },
            "finishReason": "STOP",
            "index": 0
        }
    ]
}
```

The actual response may include additional properties, such as token usage, thought signatures, and model information.

### Extracting the Generated Text

Use the TPL `JSONparse()` function to parse the response:

```text
response = JSONparse(r.responseText)
```

For the simple response structure shown above, the generated text can be extracted as follows:

```text
resultText = response.candidates[0].content.parts[0].text
```

The resulting text can be displayed to the user, assigned to a form field, or processed further.

Production applications should validate the response before attempting to access nested properties. Responses may contain errors, multiple content parts, or no generated text.

## Working with Structured JSON Responses

One of the most useful techniques when integrating AI with TransForm is asking the AI model to return structured JSON rather than ordinary narrative text.

This allows TPL to extract individual values and assign them to specific form fields.

For example, suppose an application needs to interpret a vehicle inspection observation:

```text
The left front tire is worn, the fuel tank is three-quarters full,
the mileage is 68,450, and the oil warning light is on.
```

The prompt can instruct Gemini to return a JSON object containing the following properties:

- `tireCondition`
- `fuelPercentage`
- `mileage`
- `oilWarningLight`

An illustrative response might be:

```json
{
    "tireCondition": "Worn",
    "fuelPercentage": 75,
    "mileage": 68450,
    "oilWarningLight": true
}
```

Because Gemini's generated text is contained within its outer JSON response, TPL performs two levels of JSON parsing:

```text
response = JSONparse(r.responseText)

resultText = response.candidates[0].content.parts[0].text

result = JSONparse(resultText)
```

The individual properties can then be assigned to corresponding form fields.

```text
#TireCondition = result.tireCondition
#FuelPercentage = result.fuelPercentage
#Mileage = result.mileage
#OilWarningLight = result.oilWarningLight
```

The field names and field types must correspond to those defined in the application.

### Writing Prompts for Structured Responses

When requesting structured information from Gemini, consider including:

- A description of the task.
- The information to be analyzed.
- The exact property names expected in the response.
- The expected data type of each property.
- Permitted values or numerical ranges.
- Instructions for handling missing or uncertain information.
- Instructions to return only valid JSON without Markdown formatting.

AI-generated responses should always be validated before their values are used.

The supplied request templates do not enforce a JSON response schema at the API level. Instead, the application uses prompt instructions to request structured output.

This keeps the templates flexible and reusable across different applications.

## Displaying Progress Messages

AI requests may take several seconds to complete.

To improve the user experience, TPL provides functions for displaying and dismissing progress messages.

For example:

```text
msgShowProgress("AI Analysis", "Processing your request. Please wait...")

r = ajaxSendRequestFromServer("GeminiText", prompt)

msgHideProgress()
```

The progress message should be dismissed before displaying the results or an error message.

If the application exits early after displaying a progress message, make sure the progress message is dismissed first.

## Error Handling

There are two primary categories of errors to consider.

### TransForm Request Errors

A request may fail before a usable response is received from Gemini.

Check the `error` property of the response object:

```text
if r.error
    msgShowWarning("Request Error", r.error)
    return
endif
```

Possible causes include connectivity problems, server communication issues, and request timeouts.

### Gemini API Errors

A request may successfully reach Google but return an API error.

After parsing the response, check whether Gemini has returned an error object:

```text
response = JSONparse(r.responseText)

if isDefined(response.error)
    msgShowWarning("Gemini Error", response.error.message)
    return
endif
```

Possible causes include:

- Invalid API credentials.
- An unavailable or retired model.
- Invalid request parameters.
- Usage or rate limits.
- Unsupported media formats.
- Service availability issues.

Applications should also account for unexpected response structures, missing values, and invalid AI-generated data.

## Troubleshooting

### Model Not Found

If Gemini returns an HTTP 404 error indicating that the configured model is unavailable, update the model name in the request template URL.

During development of these examples, the `gemini-2.5-flash` model returned an error indicating that it was no longer available to new users.

Changing the model to `gemini-3.5-flash-lite` resolved the issue without requiring changes to the TPL code or the request body.

### Invalid API Key

Verify that the `GeminiAPIKey` constant contains a valid API key.

Make sure the placeholder value has been replaced and that the account settings have been saved.

### Unable to Use TransForm Server Response

If TPL reports the following error:

```text
ajaxSendRequestFromServer unable to use TransForm Server response.
```

Check the following:

- Internet connectivity.
- TransForm server availability.
- The request template configuration.
- The size of the information being transmitted.
- Whether the supplied arguments are valid.
- Whether the problem also occurs with a simple text request.

This error was encountered during initial image analysis testing. A subsequent request succeeded without changes to the configuration. The original cause was not established.

### Text Requests Work but Image Requests Fail

Verify that:

- The `GeminiMedia` request template is installed.
- The photo field contains a valid image.
- `imageAsBase64()` returns a valid data URL.
- The MIME type is extracted correctly.
- The Base64 data does not include the data URL prefix.
- The arguments are passed in the correct order.
- The configured Gemini model supports image input.

Base64 encoding increases the size of binary image data by approximately 33 percent. Large photographs may therefore result in substantially larger API requests.

### Text Requests Work but Audio Requests Fail

Verify that:

- The `GeminiMedia` request template is installed.
- Microphone access is permitted on the device.
- `recordAudio()` returns a state of `recorded`.
- The MIME type and Base64 data are supplied using `ainfo.mimeType` and `ainfo.base64` in that order.
- The configured Gemini model supports audio input.
- The recording does not exceed applicable request size limits.

Try a short recording to help isolate the problem.

### The Action Button Does Nothing

If the request is initiated from a TPL action button, verify that:

- Custom TPL code is enabled.
- The action button name matches the TPL event handler.
- The action name starts with a letter and contains only alphanumeric characters.
- The action name does not contain spaces or underscores.
- The form definition and TPL code have been saved.
- The Form Filler is using the latest form definition.

For example, an action button named `AnalyzeWeld` uses the following event handler:

```text
ON *button_AnalyzeWeld

    ' Application code goes here

ENDON
```

## Security Considerations

### API Key Storage

The request templates use a server-side constant named `GeminiAPIKey` to supply the Google API key.

This avoids embedding the API key directly in the form's TPL code.

Never include actual API keys in:

- Public GitHub repositories.
- Shared TPL source code.
- Publicly distributed configuration files.
- Screenshots or demonstration videos.
- Downloadable application examples.

If an API key is accidentally exposed, revoke or rotate it.

### Access and Usage

Organizations should consider which users and applications are permitted to initiate AI requests.

Depending on the application, additional controls may be appropriate to manage API usage, costs, and access to sensitive information.

### Data Privacy

Information supplied to these request templates is transmitted to Google Gemini for processing.

This may include photographs, audio recordings, inspection records, equipment information, transcribed speech, or other business data.

Before using these templates in a production application, review:

- Google's applicable API terms and data-handling policies.
- Organizational privacy and confidentiality requirements.
- Customer contractual obligations.
- Applicable regulatory requirements.

Avoid transmitting sensitive information unless its use has been appropriately authorized.

## AI Limitations

AI-generated responses may be inaccurate, incomplete, inconsistent, or misleading.

Applications should validate generated responses and provide appropriate opportunities for human review.

AI-generated assessments should not be used as the sole basis for consequential safety, engineering, medical, regulatory, or other professional decisions.

## Reusing the Templates

The templates in this directory are intended to serve as shared infrastructure for multiple TransForm examples.

When creating a new AI-powered application, developers generally need to define:

1. The information to be supplied to Gemini.
2. The prompt describing the task.
3. The expected response format.
4. The TPL code that processes the response.
5. The form fields or application actions that use the results.

The underlying Gemini request templates can remain unchanged.

This separation makes it possible to develop new AI-powered TransForm applications without repeatedly implementing the same API integration.

## Tested Configuration

| Component | Tested Configuration |
|---|---|
| Platform | Alpha TransForm |
| Programming language | TPL |
| AI provider | Google Gemini |
| API | Gemini Developer API |
| API method | generateContent |
| Model | gemini-3.5-flash-lite |
| Authentication | API key |
| Request mechanism | ajaxSendRequestFromServer() |
| Text input | Successfully tested |
| Image input | Successfully tested |
| Audio input (`audio/mp4`) | Successfully tested |
| Structured JSON response | Successfully tested |
| Automatic form field population | Successfully tested |

Initial testing was performed in December 2026.

## Additional Resources

### Alpha TransForm

- [Alpha TransForm](https://www.alphasoftware.com/alpha-transform-overview)
- [Alpha TransForm Documentation](https://documentation.alphasoftware.com/TransFormDocumentation/)
- [TransForm Programming Language Reference](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Programming%20Language/index.xml)
- [Other Account Settings](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Central/Home/OtherAccountSettings.xml)

### Google Gemini

- [Gemini API Documentation](https://ai.google.dev/gemini-api/docs)
- [Gemini Models](https://ai.google.dev/gemini-api/docs/models)
- [Gemini Image Understanding](https://ai.google.dev/gemini-api/docs/image-understanding)
- [Gemini Audio Understanding](https://ai.google.dev/gemini-api/docs/audio)
- [Gemini API Keys](https://ai.google.dev/gemini-api/docs/api-key)
- [Google AI Studio](https://aistudio.google.com/)

### Application Examples

- [AI-Powered Weld Inspection](../../examples/ai-weld-inspection/README.md)
- [Speech to Fields](../../examples/ai-speech-to-fields/README.md)

---

Copyright © 2026 Alpha Software Corporation.
