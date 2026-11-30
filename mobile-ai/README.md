# VisionEngine AI Mobile — offline image generation

Separate from Windows and the existing Android app. Proposed ARM64 native inference using stable-diffusion.cpp with a compatible quantized SD 1.5 model, initially CPU backend. Vulkan acceleration is optional and requires device validation. No remote inference or API keys.

Pipeline: prompt -> local inference -> PNG -> project asset -> layered scene -> audio timeline -> Android MediaCodec export.

Initial benchmark: 256x256, then 384x384 and 512x512 if memory and thermal limits permit. Run one generation at a time, with cancellation, memory checks, thermal monitoring and progress callbacks. Download models only with explicit consent and verify checksums and licenses.

Acceptance: airplane-mode generation from two distinct prompts, actual PNG output, cancellation, memory pressure handling, no regression to Windows. This is an architecture specification, not an implemented inference engine or APK.
