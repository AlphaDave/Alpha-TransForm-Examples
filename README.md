# Alpha TransForm Examples

A collection of practical application examples, reusable integrations, and programming techniques for Alpha TransForm.

This repository is intended for Alpha TransForm developers, resellers, systems integrators, and anyone interested in extending TransForm's built-in capabilities using the TransForm Programming Language (TPL).

The examples demonstrate how to build applications that go beyond basic data collection by incorporating artificial intelligence, external APIs, database lookups, custom business logic, and other advanced capabilities.

Each example is designed to be installed, tested, studied, and adapted to your own applications.

## About Alpha TransForm

Alpha TransForm is a platform for building mobile and web-based data collection applications, managing collected information, creating dashboards, and automating business workflows.

While many applications can be built using TransForm's visual design tools without writing code, the TransForm Programming Language (TPL) allows developers to extend those applications with custom functionality.

TPL can be used to:

- Read, validate, calculate, and modify form field values.
- Respond to user actions and form events.
- Implement custom business logic.
- Retrieve information from external systems.
- Perform database lookups.
- Communicate with external REST APIs.
- Process photographs, audio, and other collected information.
- Integrate artificial intelligence into data collection applications.
- Create interactive and hands-free data collection experiences.

The examples in this repository demonstrate practical ways to use these capabilities.

## Application Examples

Each application example is contained in its own directory under `examples`.

### Artificial Intelligence

| Example | Description |
|---|---|
| [AI-Powered Weld Inspection](examples/ai-weld-inspection/) | Analyze a photograph of a weld using Google Gemini and automatically populate inspection fields with a visual quality score, assessment, observed defects, and inspection notes. |
| [AI-Powered Speech to Fields](examples/ai-speech-to-fields/) | Interpret spoken vehicle inspection observations using Google Gemini and automatically populate text, numeric, and button-list fields. Supports multiple recordings, preservation of existing data, appending inspection notes, and multilingual data collection. English and Spanish dictation have been successfully demonstrated, including translation of Spanish observations into English inspection notes. |

Additional examples will be added as they become available.

## Shared Integrations

The `shared` directory contains reusable configurations and integration resources that can be used by multiple applications.

These resources are designed to be application-independent, allowing developers to configure an integration once and reuse it across multiple TransForm form types.

| Integration | Description |
|---|---|
| [Google Gemini](shared/gemini/) | Reusable server-side API request templates for sending text, images, and audio to Google Gemini and processing AI-generated responses in TPL. The `GeminiText` template handles text requests, while `GeminiMedia` handles media with accompanying text instructions. |

## Getting Started

If you are new to Alpha TransForm, we recommend becoming familiar with the following areas before working with the examples:

- Navigating TransForm Central.
- Creating and editing form types.
- Collecting data using the TransForm Form Filler.
- Managing collected information.
- Enabling and editing custom TPL code.

You do not need to be an experienced programmer to install and run most of the examples in this repository.

The supplied form definitions allow you to create complete working applications without manually designing forms or writing code.

Some familiarity with programming concepts, JSON, and REST APIs will be helpful when studying or adapting the more advanced examples.

## Repository Organization

The repository is organized into two main directories:

```text
Alpha-TransForm-Examples/
│
├── README.md
│
├── examples/
│   ├── ai-weld-inspection/
│   │   ├── README.md
│   │   ├── form-definition.json
│   │   └── AnalyzeWeld.tpl
│   │
│   └── ai-speech-to-fields/
│       ├── README.md
│       ├── form-definition.json
│       ├── SpeechToFields.tpl
│       └── sample-prompts.md
│
└── shared/
    └── gemini/
        ├── README.md
        └── account-settings.json
```

### Examples Directory

Each application example may include:

| File or Directory | Purpose |
|---|---|
| `README.md` | Installation instructions, technical explanations, and testing guidance. |
| `form-definition.json` | Complete TransForm form definition, including fields, properties, and custom TPL code. |
| `.tpl` files | Separate copies of the TPL source code for reference and study. |
| `sample-prompts.md` | Sample dictation scripts or AI prompts, expected results, and suggested tests, where applicable. |
| `sample-images/` | Sample photographs for testing image-based applications, where applicable. |
| `sample-response.json` | An example response from an external service, where applicable. |
| Additional resources | Any other files required to install, run, or understand the example. |

### Shared Directory

The shared directory contains resources that can be used by more than one application.

These may include:

- Server-side API request templates.
- External service configurations.
- Reusable TPL functions.
- Integration documentation.
- Sample request and response structures.

Where possible, application examples use shared integrations rather than duplicating configuration information.

## Installing an Example

Most examples in this repository can be installed by copying a complete form definition into TransForm Central.

Always read the README in the individual example directory first, as some examples require additional configuration or access to external services.

### Step 1: Configure Any Required Integrations

Some examples communicate with external services such as Google Gemini.

If an example requires a shared integration, follow the installation instructions in the corresponding directory under `shared`.

These integrations typically only need to be configured once per TransForm account and can then be used by multiple applications.

### Step 2: Create a New Form Type

1. Sign in to TransForm Central.
2. Select the **Design** tab.
3. Create a new blank form type.
4. In the Form Properties screen, locate and expand the **Advanced Features** section.
5. Click **Edit Entire Definition As Raw JSON**.

This opens the Form JSON Properties screen, which allows you to edit the complete definition of the form type.

**Important:** Select **Edit Entire Definition As Raw JSON**, not **Edit Commands As Raw JSON**.

### Step 3: Import the Form Definition

1. Open the `form-definition.json` file in the example directory.
2. Copy the entire contents of the file.
3. Return to the Form JSON Properties screen in TransForm Central.
4. Select and delete the existing JSON.
5. Paste the supplied form definition into the editor.
6. Click **Save**.

The complete form definition includes the form fields, properties, action buttons, and custom TPL code.

You do not need to create individual fields, configure controls, or paste code into the TPL editor separately.

### Step 4: Save Your Changes

Click the save option above the Form Types list to save your changes to the TransForm server.

If the TransForm Form Filler is already open, refresh the form definitions so that the new form type becomes available.

### Step 5: Run the Example

Open the form in the TransForm Form Filler and follow the testing instructions provided in the example's README.

Depending on the example, you may need to supply photographs, record spoken observations, enter sample information, or configure access to an external service.

## Examining and Modifying the TPL Code

The complete TPL code is included in the supplied form definition.

Separate TPL source files are also provided where appropriate, allowing you to examine the code directly in GitHub without having to read the entire JSON form definition.

To examine or modify the code in TransForm Central:

1. Select the form type in the Form Designer.
2. Expand the **Advanced Features** section.
3. Click **Edit Custom Code**.

After modifying the code, save the changes and refresh the form definitions in the Form Filler before testing.

The README for each example explains the principal TPL functions and programming techniques used in the application.

## Learning TPL Through Examples

The examples in this repository are intended to complement the official TransForm documentation.

Rather than presenting programming concepts in isolation, they demonstrate how TPL can be used to solve practical business problems.

As you work through the examples, you will encounter techniques such as:

- Referencing form fields using the `#` prefix.
- Executing code in response to action button events.
- Using variables, expressions, and conditional statements.
- Creating and calling custom functions.
- Validating user input.
- Using early return statements to simplify error handling.
- Manipulating strings and processing JSON.
- Displaying messages and progress indicators.
- Encoding photographs for transmission to external services.
- Recording audio using `recordAudio()` and working with Base64-encoded audio and MIME types.
- Constructing AI prompts to extract structured information from images and audio.
- Validating AI-generated JSON and handling common Markdown code fences.
- Mapping AI-generated values to predefined button-list choices.
- Preserving existing form values and appending notes across multiple recordings.
- Collecting standardized data from spoken observations in different languages.
- Making server-side API requests using `ajaxSendRequestFromServer()`.
- Processing external service responses.
- Automatically populating form fields with calculated or retrieved information.

The techniques demonstrated in one example can often be reused in entirely different applications.

## Adapting the Examples

The supplied applications are intended to serve as starting points for your own development.

For example, an application that uses artificial intelligence to evaluate a photograph of a weld could be adapted to:

- Inspect manufactured products for visible defects.
- Assess equipment condition.
- Document vehicle damage.
- Identify inventory items.
- Read equipment nameplates.
- Inspect packaging and labeling.
- Extract information from photographed documents.

Similarly, the Speech to Fields example could be adapted to:

- Record equipment maintenance observations and field service reports.
- Collect manufacturing quality and safety inspection data.
- Document delivery exceptions and inventory discrepancies.
- Capture agricultural observations and property condition assessments.
- Enable multilingual data collection using a common set of structured form fields.

Unlike conventional speech-to-text, Speech to Fields interprets spoken observations and distributes the information across individual form fields. Users can provide additional observations or corrections in subsequent recordings without clearing unrelated information.

English and Spanish input have been successfully demonstrated, including automatic translation of Spanish inspection notes into English. Other languages and mixed-language recordings should be tested before production use. If a particular output language is required, developers should explicitly specify it in the AI prompt and validate the results.

Both AI examples use the same shared `GeminiMedia` request template, demonstrating how a single server-side integration can support image analysis and audio interpretation.

In many cases, the underlying integration can remain unchanged while the form fields, instructions, and business logic are modified to suit a different application.

Developers are encouraged to examine how the examples work and identify opportunities to reuse the same techniques in their own projects.

## External Services and API Keys

Some examples require access to third-party services.

Depending on the example, you may need to:

- Create an account with an external service provider.
- Obtain an API key or other authentication credentials.
- Configure server-side request templates.
- Enable billing or establish usage limits.

Third-party services may have associated costs, usage restrictions, or data-handling requirements.

Where appropriate, the examples use TransForm's server-side request functionality to avoid embedding API credentials in client-side TPL code.

Never include actual API keys, passwords, or other sensitive credentials in public repositories, shared source code, or publicly distributed form definitions.

## Security and Data Privacy

Applications that communicate with external services may transmit collected information outside the TransForm platform.

This information may include photographs, audio recordings, inspection records, transcribed or translated speech, equipment information, or other business data.

Before adapting an example for production use, review the applicable:

- Organizational security policies.
- Privacy and confidentiality requirements.
- Third-party service terms.
- Customer contractual obligations.
- Regulatory requirements.

Developers should also implement appropriate access controls, input validation, error handling, and usage monitoring for their production applications.

## Artificial Intelligence Considerations

Several examples in this repository demonstrate how artificial intelligence can be incorporated into TransForm applications.

AI-generated results may be inaccurate, incomplete, or inconsistent.

Applications should validate AI-generated information and provide appropriate opportunities for human review. This includes reviewing information extracted from photographs and audio, as well as AI-generated translations and summaries.

AI-generated assessments should not be used as the sole basis for consequential safety, engineering, medical, regulatory, or other professional decisions.

The AI examples are intended to demonstrate integration techniques and application development capabilities, rather than provide certified or independently validated decision-making systems.

## Compatibility and Maintenance

The examples are developed and tested using Alpha TransForm and the external services identified in their respective README files.

TransForm capabilities and third-party APIs may change over time.

In particular, AI providers may introduce new models, retire existing models, or change API requirements.

Refer to the README for each example or shared integration for information about the configuration used during development and testing.

Additional validation, security controls, and error handling may be necessary before deploying an example in a production environment.

## Documentation and Learning Resources

### Alpha TransForm

- [Alpha TransForm Product Overview](https://www.alphasoftware.com/alpha-transform-overview)
- [Alpha TransForm Documentation](https://documentation.alphasoftware.com/TransFormDocumentation/)
- [TransForm Programming Language Reference](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Programming%20Language/index.xml)
- [Other Account Settings](https://documentation.alphasoftware.com/TransFormDocumentation/pages/Guides/TransForm%20Central/Home/OtherAccountSettings.xml)

### Alpha Software

- [Alpha Software Website](https://www.alphasoftware.com/)

## Feedback and Suggestions

Suggestions for additional examples, improvements to existing examples, and corrections to the documentation are welcome.

If you encounter a problem with an example, please include the following information when reporting it:

- The name of the example.
- The steps required to reproduce the problem.
- Any error messages received.
- Whether you are using the mobile or web-based TransForm Form Filler.
- Relevant configuration information, excluding API keys and other sensitive credentials.

## About This Repository

This repository is maintained as a learning resource for the Alpha TransForm developer community.

Its goal is to help developers, resellers, and systems integrators discover what is possible with Alpha TransForm and provide practical starting points for building their own applications.

New examples and reusable integrations will be added over time.

---

Copyright © 2026 Alpha Software Corporation.
