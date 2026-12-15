# Security and publication notes

- `FASTTASK_API_KEY` is intentionally an empty string in `FastTask.xcodeproj/xcshareddata/xcschemes/FastTaskimport.xcscheme`.
- The Swift client reads this key from the Xcode Run environment during local testing. Do not commit a value in the scheme, `.env`, shell history, screenshots, or other files.
- An Azure Functions host key authenticates requests to a Function App but does not authenticate individual users. Never embed it in a publicly distributed iOS application. Use a proper sign-in / API-authentication design for production.
- The Java backend source is excluded from this frontend portfolio ZIP. Java work is credited to the original team developer, Siavjyothi Gunupati. Publication of shared team source should be handled separately with appropriate permissions and attribution.
- Do not check in `DerivedData`, `xcuserdata`, Xcode per-user workspace settings, deployment archives, `.local.settings.json`, `local.settings.json`, or anything containing database credentials.
- If an earlier archive contained a live function key and was shared publicly, rotate that key in Azure and replace the key in local Xcode settings.
