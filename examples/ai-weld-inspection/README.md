
# AI-Powered Weld Inspection with Alpha TransForm

This example demonstrates how to integrate artificial intelligence into an Alpha TransForm application using the TransForm Programming Language (TPL) and the Google Gemini API.

An inspector takes a photograph of a weld and presses the Analyze Weld button. The application sends the photograph to Gemini for visual analysis and automatically populates the form with a quality score, visual assessment, observed defects, and inspection notes.

The example illustrates how developers can extend TransForm's built-in data collection capabilities by integrating external AI services without having to develop a separate server application or middleware.

A complete form definition is provided, allowing you to install and run the example without manually creating form fields or writing any TPL code.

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

## Files in This Directory

| File | Description |
|---|---|
| `README.md` | Installation instructions and technical explanation. |
| `form-definition.json` | Complete TransForm form definition, including all fields, properties, and TPL code. |
| `AnalyzeWeld.tpl` | A separate copy of the TPL source code for reference and study. |

The shared Gemini API request templates are located in the [shared/gemini](../../shared/gemini/) directory.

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

## Installation

Installing this example involves two tasks:

1. Configure the shared Gemini API request templates in your TransForm account.
2. Create a new form type using the supplied form definition.

The supplied form definition includes all fields, form properties, action buttons, and custom TPL code. You do not need to create any fields manually or enter code into the TPL editor.

### Step 1: Configure the Gemini API

Follow the installation instructions in the [Google Gemini Integration README](../../shared/gemini/README.md).

The shared Gemini configuration includes two server-side request templates:

- `GeminiText` for text-based requests.
- `GeminiMedia` for requests containing Base64-encoded media and text instructions. The same template has been tested with both images and audio.

This example uses the `GeminiMedia` template.

If you have already installed the shared Gemini configuration for another TransForm example, you can skip this step. The Gemini request templates only need to be installed once per TransForm account.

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

The blank form type will be replaced with the complete Weld Inspection Form, including:

- Form name and identifier.
- All required form fields and their properties.
- The Analyze Weld action button.
- The complete custom TPL code.

There is no need to open the TPL editor, enable custom code manually, or configure individual fields.

### Step 4: Save the Form Type to the Server

Click the save option above the Form Types list to save your changes to the TransForm server.

If you already have the TransForm Form Filler open, refresh the form definitions so that the new form type becomes available.

The application is now ready to use.

## Running the Example

1. Open the TransForm Form Filler.
2. Create a new instance of the Weld Inspection Form.
3. Capture or supply a photograph of a weld.
4. Press **Analyze Weld**.
5. Wait for the AI analysis to complete.
6. Review the automatically populated inspection results.
7. Edit or supplement the results as necessary.
8. Submit the completed form.

The application displays a progress message while Gemini analyzes the photograph. When the analysis is complete, the progress message disappears and the inspection fields are populated automatically.

## How It Works

The application performs the following operations:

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

## Understanding the Form Design

The supplied form definition contains the following fields.

These are provided for reference. You do not need to create them manually.

| Field Label | Field Name | Field Type |
|---|---|---|
| Weld Photo | `WeldPhoto` | Photo |
| Quality Score (1-10) | `QualityScore` | Integer |
| Visual Assessment | `Assessment` | Text |
| Observed Defects | `Defects` | Multiline Text |
| Inspection Notes | `InspectionNotes` | Multiline Text |

The form also contains an action button with the following properties:

| Property | Value |
|---|---|
| Button Label | Analyze Weld |
| Button Action Name | `AnalyzeWeld` |

Custom TPL code is enabled for the form type.

### Important: Action Button Names

Action button names must be alphanumeric, start with a letter, and must not contain spaces or underscores.

Use `AnalyzeWeld`, not `Analyze_Weld`.

The corresponding TPL event handler is:

```text
ON *button_AnalyzeWeld

    ' Custom code goes here

ENDON
```

When the user presses the Analyze Weld button, TransForm executes the code contained within this event handler.

## Understanding the TPL Code

The complete TPL source code is included in the form definition.

A separate copy is provided in [AnalyzeWeld.tpl](AnalyzeWeld.tpl) for reference and study.

If you would like to examine or modify the code within TransForm Central:

1. Select the Weld Inspection Form in the Form Designer.
2. Expand Advanced Features.
3. Click Edit Custom Code.

The following sections explain the principal techniques used in the application.

### Checking That a Photograph Has Been Supplied

Before attempting to analyze the photograph, the application checks whether the photo field contains a value.

```text
if !#WeldPhoto
    msgShowWarning("No Photo", "Please take a photograph first.")
    return
endif
```

In TPL, the `#` prefix is used to reference form fields.

The `return` statement terminates execution of the event handler if no photograph has been supplied.

This technique is commonly known as an early return or guard clause. It allows the application to check for invalid conditions and exit early, rather than placing the remaining code inside a series of nested conditional statements.

### Converting an Image to Base64

The `imageAsBase64()` function converts the photograph stored in the WeldPhoto field into a Base64 data URL.

```text
photoData = imageAsBase64(#WeldPhoto)
```

Base64 is a method of representing binary data, such as a photograph, as a string of text. This allows the image to be included in a JSON request sent to an external API.

The resulting data URL includes both the image MIME type and the encoded image data.

For example, a JPEG image might produce a string beginning with:

```text
data:image/jpeg;base64,/9j/4AAQSkZJRg...
```

A PNG image might produce a string beginning with:

```text
data:image/png;base64,iVBORw0KGgo...
```

Gemini expects the MIME type and Base64 data to be supplied separately.

The application uses the TPL string functions `indexOf()` and `substring()` to extract these values.

```text
semicolonPos = indexOf(photoData, ";")
commaPos = indexOf(photoData, ",")

mimeType = substring(photoData, 5, semicolonPos)
base64Data = substring(photoData, commaPos + 1)
```

Extracting the MIME type dynamically allows the application to work with different supported image formats, including JPEG and PNG.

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

| Property | Expected Type | Description |
|---|---|---|
| `weldDetected` | Boolean | Whether an identifiable weld can be evaluated. |
| `qualityScore` | Integer | Visual quality score from 1 to 10, or 0 if the image cannot be evaluated. |
| `assessment` | String | Short visual assessment. |
| `defects` | String | Description of visible or suspected defects. |
| `inspectionNotes` | String | Inspection observations and recommendations. |

This makes it possible for TPL to extract individual values and populate the corresponding form fields.

The prompt is defined in the TPL code rather than in the Gemini request template. This allows the same request template to be reused for many different applications.

The prompt also instructs Gemini to distinguish visible defects from suspected defects and avoid unsupported conclusions about internal defects, penetration, structural integrity, or compliance with welding standards.

### Calling the Gemini API

The following TPL statement calls the server-side request template:

```text
r = ajaxSendRequestFromServer("GeminiMedia", prompt, mimeType, base64Data)
```

The first argument identifies the request template configured in Other Account Settings.

The remaining arguments supply the information required by the template:

| Argument | Value |
|---|---|
| 1 | Text prompt containing the inspection instructions. |
| 2 | Image MIME type. |
| 3 | Base64-encoded image data. |

The returned object contains information about the request, including the response text and any request errors.

The Gemini API key is supplied by the TransForm server and does not need to be included in the form's TPL code.

This approach separates the API configuration from the application logic. The API endpoint, model, authentication credentials, and HTTP request structure are defined in Other Account Settings.

For more information about configuring and using server-side Gemini requests, see the [shared Gemini integration documentation](../../shared/gemini/README.md).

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

The supplied Gemini request template does not enforce a JSON response schema at the API level. Instead, the TPL prompt requests a specific JSON structure, and the application performs checks on the returned results.

This keeps the Gemini request template flexible and reusable across different applications.

### Populating the Form Fields

Once the inspection results have been parsed and the quality score has been validated, the application assigns the values to the corresponding TransForm fields.

```text
#QualityScore = inspection.qualityScore
#Assessment = inspection.assessment
#Defects = inspection.defects
#InspectionNotes = inspection.inspectionNotes
```

The results appear in the form automatically and can be reviewed or edited by the inspector.

This is an important distinction between simply displaying an AI-generated response and integrating AI into a data collection application.

By populating individual form fields, the application produces structured data that can be stored, searched, exported, analyzed in dashboards, and used in subsequent workflows.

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

The progress message is dismissed before the application displays any subsequent request error or processes the returned inspection results.

If the application exits early after displaying a progress message, it should dismiss the progress message before returning.

### Error Handling

The example includes checks for several conditions:

- No photograph has been supplied.
- The photograph cannot be encoded.
- The server request fails.
- Gemini returns an API error.
- The AI response cannot be parsed.
- The photograph does not contain an identifiable weld.
- The quality score is invalid or outside the expected range.

The example uses early return statements to terminate the event handler when an error occurs.

This technique avoids deeply nested conditional statements and makes the code easier to read and maintain.

Production applications may require additional validation, error handling, and retry logic.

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

The scoring criteria can be customized by modifying the AI prompt in the TPL code.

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

### The Analyze Weld Button Does Nothing

If you have modified the supplied form definition, check that:

- Custom TPL code is enabled for the form type.
- The Button Action Name is `AnalyzeWeld`.
- The TPL event handler uses the corresponding name.
- The action name does not contain underscores or spaces.
- The TPL code and form definition have been saved.
- The Form Filler is using the latest form definition.

### The Server Request Fails

Check that:

- The shared Gemini configuration has been installed.
- The `GeminiMedia` request template exists in Other Account Settings.
- The Gemini API key is valid.
- The device has internet connectivity.
- The configured Gemini model is available.
- The request has not exceeded applicable service limits.

For additional troubleshooting information, see the [shared Gemini integration documentation](../../shared/gemini/README.md).

### Unable to Use TransForm Server Response

During initial development of this example, the following error was encountered:

```text
ajaxSendRequestFromServer unable to use TransForm Server response.
```

A subsequent request succeeded without changes to the configuration. The original cause was not established.

If you encounter this error, check your internet connection, verify the request template configuration, and try the request again.

If the problem persists, try a smaller image or test the `GeminiText` request template to help isolate the problem.

### Gemini Returns a Model Not Found Error

Google periodically updates and retires AI models.

If the configured model is no longer available, update the model name in the server request template to an available Gemini model that supports image input.

The model is configured in Other Account Settings, so changing to a compatible model does not require modifying the form definition or its TPL code.

### The AI Returns Unexpected Results

AI-generated results depend on the quality of the photograph, the instructions supplied in the prompt, and the capabilities of the selected model.

Try improving the lighting, camera angle, focus, or framing of the photograph.

You can also modify the prompt to provide more specific inspection criteria.

## Adapting This Example

The `GeminiMedia` request template is not specific to weld inspection or image analysis. It is also used by the Speech to Fields example to process audio recordings.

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

To adapt this example, you would typically:

1. Create or modify a form to contain the appropriate fields.
2. Modify the TPL prompt to describe the new image analysis task.
3. Define the JSON properties that Gemini should return.
4. Update the TPL code that validates the response.
5. Assign the returned values to the appropriate form fields.

The underlying `GeminiMedia` request template can remain unchanged.

The same general approach can also be used with other AI services that support image input and structured responses.

## Security and Data Privacy

The Gemini API key is stored as a server-side constant in Other Account Settings rather than embedded in the form's TPL code.

Never include an actual API key in a public GitHub repository, shared source code, or publicly distributed example.

Photographs and any accompanying information supplied to Gemini are transmitted to an external AI service for processing.

Before using this approach with production data, organizations should review applicable privacy, confidentiality, regulatory, and data-handling requirements.

Organizations should also consider appropriate controls for managing API access, usage, and costs.

## Important Limitations

This example is intended to demonstrate AI integration with Alpha TransForm.

It is not a certified welding inspection system.

AI-generated visual assessments should not be used as the sole basis for determining structural integrity, weld acceptance, regulatory compliance, or safety.

A photograph cannot reliably reveal internal defects or establish weld penetration or structural strength.

AI-generated results may be inaccurate, incomplete, or inconsistent, even when the same photograph is analyzed more than once.

All AI-generated results should be reviewed by appropriately qualified personnel before being used to make consequential inspection decisions.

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

Successful image analysis, structured JSON parsing, and automatic form field population were demonstrated in December 2026.

## Additional Resources

### Alpha TransForm

- [Alpha TransForm](https://www.alphasoftware.com/alpha-transform-overview)
- [Alpha TransForm Documentation](https://documentation.alphasoftware.com/TransFormDocumentation/)
- [TransForm Programming Language Reference](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Programming%20Language/index.xml)
- [Other Account Settings](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Central/Home/OtherAccountSettings.xml)

### Google Gemini

- [Google Gemini API Documentation](https://ai.google.dev/gemini-api/docs)
- [Gemini Models](https://ai.google.dev/gemini-api/docs/models)
- [Gemini Image Understanding](https://ai.google.dev/gemini-api/docs/image-understanding)
- [Google AI Studio](https://aistudio.google.com/)

### Shared Integration Resources

- [Shared Gemini Integration](../../shared/gemini/README.md)

---

Copyright © 2026 Alpha Software Corporation.
