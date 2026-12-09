
# AI-Powered Weld Inspection with Alpha TransForm

This example demonstrates how to integrate artificial intelligence into an Alpha TransForm application using the TransForm Programming Language (TPL) and the Google Gemini API.

An inspector takes a photograph of a weld and presses the Analyze Weld button. The application sends the photograph to Gemini for visual analysis and automatically populates the form with a quality score, visual assessment, observed defects, and inspection notes.

The example illustrates how developers can extend TransForm's built-in data collection capabilities by integrating external AI services without having to develop a separate server application or middleware.

## What You Will Learn

This example demonstrates several useful TPL programming techniques:

- Executing custom TPL code from an action button.
- Reading and setting form field values.
- Converting a photograph to Base64.
- Extracting the MIME type and image data from a data URL.
- Configuring server-side API request templates.
- Calling an external REST API using `ajaxSendRequestFromServer()`.
- Constructing prompts for an AI service.
- Requesting structured JSON responses from an AI model.
- Parsing nested JSON responses using `JSONparse()`.
- Displaying and dismissing progress messages.
- Handling errors and validating responses.
- Using early return statements to simplify error handling.

These techniques can be applied to many other TransForm applications beyond weld inspection.

## How It Works

1. The inspector captures or supplies a photograph of a weld.
2. The inspector presses the Analyze Weld button.
3. TPL converts the photograph to Base64 using `imageAsBase64()`.
4. TPL extracts the image MIME type and Base64-encoded image data.
5. TPL constructs a prompt describing the inspection criteria and expected response format.
6. TPL calls `ajaxSendRequestFromServer()` to send the prompt and image to Google Gemini.
7. Gemini analyzes the photograph and returns structured inspection results.
8. TPL parses and validates the response.
9. The inspection results are automatically entered into the appropriate form fields.

The inspector can then review the results before submitting the form.

## Prerequisites

To run this example, you will need:

- An Alpha TransForm account.
- Permission to create and edit form types.
- Permission to modify Other Account Settings in TransForm Central.
- A Google Gemini API key.
- Internet connectivity when performing the AI analysis.
- One or more photographs of welds for testing.

A Gemini API key can be obtained through [Google AI Studio](https://aistudio.google.com/apikey).

Depending on your Google account and API usage, charges may apply.

## Form Design

Create a TransForm form type called **Weld Inspection Form** with the following fields:

| Field Label | Field Name | Field Type |
|---|---|---|
| Weld Photo | `WeldPhoto` | Photo |
| Quality Score (1-10) | `QualityScore` | Integer |
| Visual Assessment | `Assessment` | Text |
| Observed Defects | `Defects` | Multiline Text |
| Inspection Notes | `InspectionNotes` | Multiline Text |

Add an action button with the following properties:

| Property | Value |
|---|---|
| Button Label | Analyze Weld |
| Button Action Name | `AnalyzeWeld` |

Enable custom TPL code for the form type.

### Important: Action Button Names

Action button names must be alphanumeric, start with a letter, and must not contain spaces or underscores.

Use `AnalyzeWeld`, not `Analyze_Weld`.

The corresponding TPL event handler is:

```text
ON *button_AnalyzeWeld

    ' Custom code goes here

ENDON
```

## Configuring the Gemini API

This example uses the Google Gemini Developer API and the `gemini-3.5-flash-lite` model.

The API endpoint is:

```text
https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent
```

Rather than calling Gemini directly from the device, this example uses TransForm's server-side request functionality.

Server-side requests are configured in Other Account Settings in TransForm Central.

The request template used by this example is named `GeminiImage`.

It accepts three arguments:

| Argument | Description |
|---|---|
| 1 | Text prompt containing instructions for Gemini |
| 2 | Image MIME type, such as `image/jpeg` or `image/png` |
| 3 | Base64-encoded image data |

The template constructs the HTTP request, supplies the API key, and sends the request to Gemini.

### Installing the Request Template

1. Open TransForm Central.
2. Navigate to Other Account Settings.
3. Open the supplied `account-settings.json` file.
4. Replace the API key placeholder with your own Gemini API key.
5. Merge the supplied configuration into your existing account settings.
6. Save your changes.

Do not overwrite unrelated settings that may already exist in your account.

### API Key Security

The Gemini API key is stored as a server-side constant in the account settings rather than embedded in the TPL code.

This prevents the key from having to be included in the form's client-side code.

Never include an actual API key in a public GitHub repository, shared source code, or publicly distributed example.

## Installing the TPL Code

1. Open the Weld Inspection Form in the TransForm Form Designer.
2. Enable custom code for the form type.
3. Open the TPL editor.
4. Copy the contents of `AnalyzeWeld.tpl` into the editor.
5. Save the TPL code.
6. Save the form definition to the TransForm server.
7. Refresh the form definitions in your TransForm Form Filler.

## Understanding the TPL Code

### Converting an Image to Base64

The `imageAsBase64()` function converts the photograph stored in the WeldPhoto field into a Base64 data URL.

```text
photoData = imageAsBase64(#WeldPhoto)
```

The resulting string includes both the image MIME type and the encoded image data.

For example:

```text
data:image/jpeg;base64,/9j/4AAQSkZJRg...
```

Gemini expects the MIME type and Base64 data to be supplied separately.

The example uses the TPL string functions `indexOf()` and `substring()` to extract these two values.

This approach allows the application to work with different supported image formats, including JPEG and PNG.

### Constructing the AI Prompt

The TPL code constructs a text prompt that tells Gemini what to evaluate and how to format its response.

The inspection criteria include:

- Weld bead consistency.
- Uniformity.
- Visible porosity.
- Undercutting.
- Spatter.
- Visible cracks.
- Burn-through.
- Overall visible workmanship.

The prompt also asks Gemini to determine whether the photograph contains an identifiable weld.

Rather than requesting an unstructured narrative response, the prompt requests a JSON object with predefined properties.

This makes it possible for TPL to extract individual values and populate the corresponding form fields.

### Calling the Gemini API

The following TPL statement calls the server-side request template:

```text
r = ajaxSendRequestFromServer("GeminiImage", prompt, mimeType, base64Data)
```

The first argument identifies the request template configured in Other Account Settings.

The remaining arguments supply the prompt, image MIME type, and Base64-encoded image data.

The returned object contains information about the request, including the response text and any request errors.

### Parsing the AI Response

Gemini returns a JSON response containing the generated text.

Because the prompt requests a JSON object, the generated text itself contains another JSON object.

The application therefore performs two levels of JSON parsing.

First, it parses the outer Gemini response:

```text
response = JSONparse(r.responseText)
```

Next, it extracts the generated text:

```text
resultText = response.candidates[0].content.parts[0].text
```

Finally, it parses the generated inspection results:

```text
inspection = JSONparse(resultText)
```

The complete example also handles Markdown code fences that may occasionally be included in an AI-generated response.

### Populating the Form Fields

Once the inspection results have been parsed and validated, the application assigns the values to the corresponding TransForm fields.

```text
#QualityScore = inspection.qualityScore
#Assessment = inspection.assessment
#Defects = inspection.defects
#InspectionNotes = inspection.inspectionNotes
```

In TPL, the `#` prefix is used to reference form fields.

### Displaying a Progress Message

AI requests may take several seconds to complete.

The example uses `msgShowProgress()` to inform the inspector that the photograph is being analyzed.

```text
msgShowProgress("AI Weld Inspection", "Analyzing weld photograph. Please wait...")
```

When the request completes, the progress message is dismissed using:

```text
msgHideProgress()
```

### Error Handling

The example includes checks for several conditions:

- No photograph has been supplied.
- The photograph cannot be encoded.
- The server request fails.
- Gemini returns an API error.
- The AI response cannot be parsed.
- The photograph does not contain an identifiable weld.
- The quality score is outside the expected range.

The example uses early return statements to terminate the event handler when an error occurs.

For example:

```text
if !#WeldPhoto
    msgShowWarning("No Photo", "Please take a photograph first.")
    return
endif
```

This technique avoids deeply nested conditional statements and makes the code easier to read and maintain.

## Example AI Response

The following is an illustrative example of the structured JSON generated by Gemini:

```json
{
    "weldDetected": true,
    "qualityScore": 2,
    "assessment": "Visible Defects",
    "defects": "Visible burn-through holes, irregular weld bead, and excessive spatter.",
    "inspectionNotes": "The weld exhibits poor visible workmanship. Further evaluation by a qualified weld inspector is recommended."
}
```

The application extracts these values and enters them into the form automatically.

Actual results will vary depending on the photograph and the AI model.

## Quality Scoring

The application requests a visual quality score from 1 to 10.

| Score | General Interpretation |
|---|---|
| 1-3 | Poor visible workmanship |
| 4-6 | Visible issues requiring review |
| 7-8 | Generally good visible workmanship |
| 9-10 | Excellent visible workmanship |

These ranges are illustrative and are not based on a formal welding inspection standard.

The scoring criteria can be customized by modifying the AI prompt.

## Running the Example

1. Open the Weld Inspection Form in the TransForm Form Filler.
2. Create a new form instance.
3. Capture or supply a photograph of a weld.
4. Press Analyze Weld.
5. Wait for the AI analysis to complete.
6. Review the automatically populated inspection results.
7. Edit or supplement the results as necessary.
8. Submit the completed form.

## Suggested Tests

When testing the example, try a variety of photographs and conditions.

| Test | Expected Behavior |
|---|---|
| Photograph of a good-quality weld | Favorable assessment and relatively high score |
| Photograph of a poor-quality weld | Visible defects identified and relatively low score |
| Photograph of a questionable weld | Assessment recommending further review |
| Photograph unrelated to welding | Unable to evaluate |
| No photograph supplied | Warning message |
| Invalid API key | Request or API error message |
| No internet connection | Request error message |

AI-generated assessments may vary between requests, even when the same photograph is supplied.

## Troubleshooting

### The Analyze Weld Button Does Nothing

Check that:

- Custom TPL code is enabled for the form type.
- The Button Action Name is `AnalyzeWeld`.
- The TPL event handler uses the corresponding name.
- The action name does not contain underscores or spaces.
- The TPL code and form definition have been saved.
- The Form Filler is using the latest form definition.

### The Server Request Fails

Check that:

- The `GeminiImage` request template exists in Other Account Settings.
- The Gemini API key is valid.
- The device has internet connectivity.
- The configured Gemini model is available.
- The request has not exceeded applicable service limits.

### Gemini Returns a Model Not Found Error

Google periodically updates and retires AI models.

If the configured model is no longer available, update the model name in the server request template to an available Gemini model that supports image input.

### The AI Returns Unexpected Results

AI-generated results depend on the quality of the photograph, the instructions supplied in the prompt, and the capabilities of the selected model.

Try improving the lighting, camera angle, focus, or framing of the photograph.

You can also modify the prompt to provide more specific inspection criteria.

## Adapting This Example

The Gemini image request template is not specific to weld inspection.

It can be reused in other TransForm applications by changing the prompt, the expected JSON response, and the destination form fields.

Potential applications include:

- Manufacturing quality inspections.
- Equipment condition assessments.
- Vehicle damage inspections.
- Product defect identification.
- Packaging and labeling inspections.
- Inventory identification.
- Reading equipment nameplates.
- Extracting information from photographed documents.
- Facility maintenance inspections.
- Construction site inspections.

The same general approach can also be used with other AI services that support image input and structured responses.

## Important Limitations

This example is intended to demonstrate AI integration with Alpha TransForm.

It is not a certified welding inspection system.

AI-generated visual assessments should not be used as the sole basis for determining structural integrity, weld acceptance, regulatory compliance, or safety.

A photograph cannot reliably reveal internal defects or establish weld penetration or structural strength.

All AI-generated results should be reviewed by appropriately qualified personnel before being used to make consequential inspection decisions.

Photographs are transmitted to an external AI service for processing. Organizations should review applicable privacy, confidentiality, and data-handling requirements before using this approach with production data.

## Additional Resources

- [Alpha TransForm](https://www.alphasoftware.com/alpha-transform-overview)
- [Alpha TransForm Documentation](https://documentation.alphasoftware.com/TransFormDocumentation/)
- [TransForm Programming Language Reference](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Programming%20Language/index.xml)
- [Google Gemini API Documentation](https://ai.google.dev/gemini-api/docs)
- [Google AI Studio](https://aistudio.google.com/)

---

Copyright © 2026 Alpha Software Corporation.

