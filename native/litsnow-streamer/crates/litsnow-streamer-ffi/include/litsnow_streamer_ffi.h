#ifndef LITSNOW_STREAMER_FFI_H
#define LITSNOW_STREAMER_FFI_H

#include <stddef.h>
#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define LITSNOW_STREAMER_FFI_ABI_VERSION 18u
#define LITSNOW_STREAMER_FRAME_TIMING_CAPTURE 1u
#define LITSNOW_STREAMER_FRAME_TIMING_PACED 2u
#define LITSNOW_STREAMER_FRAME_TIMING_PRESENTATION 4u

#define LITSNOW_STREAMER_PRESENTATION_VERSION 1u
#define LITSNOW_STREAMER_PRESENTATION_QT_QUEUED 1u
#define LITSNOW_STREAMER_PRESENTATION_PRESENT_RETURN 2u
#define LITSNOW_STREAMER_PRESENTATION_PLATFORM_PRESENTED 3u
#define LITSNOW_STREAMER_PRESENTATION_RENDER_DURATION 1u
#define LITSNOW_STREAMER_PRESENTATION_COMPLETION_DURATION 2u
#define LITSNOW_STREAMER_PRESENTATION_VSYNC_INTERVAL 4u
#define LITSNOW_STREAMER_PRESENTATION_COMPLETION_AGE 8u
#define LITSNOW_STREAMER_PRESENTATION_REQUIRED_FIELDS 15u
#define LITSNOW_STREAMER_GENERIC_HID_VERSION 1u
#define LITSNOW_STREAMER_EVENT_SESSION_TIMER "session-timer"
#define LITSNOW_STREAMER_EVENT_TEXT_INPUT_ERROR "text-input-error"
#define LITSNOW_STREAMER_TERMINATION_SOURCE_SERVER "nvst-server"
#define LITSNOW_STREAMER_TIMER_IDLE_WARNING 4u
#define LITSNOW_STREAMER_TIMER_IDLE_EXPIRY 5u
#define LITSNOW_STREAMER_MAX_TEXT_BYTES 65536u
#define LITSNOW_STREAMER_VULKAN_DEVICE_INFO_VERSION 1u
#define LITSNOW_STREAMER_GRAPHICS_CONTEXT_VERSION 3u
#define LITSNOW_STREAMER_RENDER_COMMAND_VERSION 3u

#define LITSNOW_STREAMER_GRAPHICS_API_D3D11 1u
#define LITSNOW_STREAMER_GRAPHICS_API_VULKAN 2u
#define LITSNOW_STREAMER_GRAPHICS_API_METAL 3u
#define LITSNOW_STREAMER_GRAPHICS_CAP_VULKAN_DMABUF_IMPORT 1u
#define LITSNOW_STREAMER_GRAPHICS_CAP_VULKAN_DMABUF_BUFFER_IMPORT 2u

#define LITSNOW_STREAMER_TEXTURE_FORMAT_RGBA8 1u
#define LITSNOW_STREAMER_TEXTURE_FORMAT_RGB10A2 2u
#define LITSNOW_STREAMER_TEXTURE_FORMAT_RGBA16F 3u

#define LITSNOW_STREAMER_COLOR_SPACE_SDR709 0u
#define LITSNOW_STREAMER_COLOR_SPACE_PQ2020 1u
#define LITSNOW_STREAMER_COLOR_SPACE_HLG2020 2u

#define LITSNOW_STREAMER_LOCAL_ACTION_GUIDE 1u
#define LITSNOW_STREAMER_LOCAL_ACTION_SCREENSHOT 2u
#define LITSNOW_STREAMER_LOCAL_ACTION_RECORDING_TOGGLE 3u

typedef struct LitsnowStreamer LitsnowStreamer;
typedef struct LitsnowStreamerFrame LitsnowStreamerFrame;
typedef struct LitsnowStreamerVulkanDevice LitsnowStreamerVulkanDevice;

typedef struct LitsnowGenericHidInterface {
    uint32_t version;
    size_t struct_size;
    uint8_t slot;
    uint8_t interface_number;
    uint16_t reserved;
    uint64_t incarnation;
    uint16_t vendor;
    uint16_t product;
    uint16_t revision;
    uint16_t reserved2;
    const uint8_t *descriptor;
    size_t descriptor_len;
} LitsnowGenericHidInterface;

typedef struct LitsnowGenericHidReport {
    uint32_t version;
    size_t struct_size;
    uint8_t slot;
    uint8_t interface_number;
    uint8_t operation;
    uint8_t error;
    uint64_t incarnation;
    const uint8_t *bytes;
    size_t byte_count;
} LitsnowGenericHidReport;

typedef struct LitsnowGenericHidOutput {
    uint32_t version;
    size_t struct_size;
    uint8_t slot;
    uint8_t interface_number;
    uint8_t operation;
    uint8_t reserved;
    uint64_t incarnation;
    size_t byte_count;
    uint8_t bytes[256];
} LitsnowGenericHidOutput;

typedef enum LitsnowGenericHidAdmissionState {
    LITSNOW_GENERIC_HID_PENDING = 0,
    LITSNOW_GENERIC_HID_ADMITTED = 1,
    LITSNOW_GENERIC_HID_DECLINED = 2
} LitsnowGenericHidAdmissionState;

typedef struct LitsnowGenericHidAdmission {
    uint8_t slot;
    uint8_t admission;
    uint8_t reserved[6];
    uint64_t incarnation;
} LitsnowGenericHidAdmission;

typedef struct LitsnowGenericHidAdmissions {
    uint32_t version;
    size_t struct_size;
    size_t count;
    LitsnowGenericHidAdmission devices[8];
} LitsnowGenericHidAdmissions;

typedef struct LitsnowStreamerVulkanDeviceInfo {
    uint32_t version;
    size_t struct_size;
    void *instance;
    void *physical_device;
    void *device;
    void *graphics_queue;
    uint32_t graphics_queue_family_index;
    uint32_t graphics_queue_index;
    uint32_t api_version;
} LitsnowStreamerVulkanDeviceInfo;

typedef void (*LitsnowStreamerCallback)(
    const uint8_t *bytes,
    size_t length,
    void *user_data);

typedef void (*LitsnowStreamerFrameAvailableCallback)(void *user_data);

typedef void (*LitsnowStreamerCursorCallback)(
    const uint8_t *start_id,
    size_t start_id_length,
    const uint8_t *bytes,
    size_t length,
    void *user_data);

typedef struct LitsnowStreamerConfig {
    uint32_t abi_version;
    size_t struct_size;
    size_t command_queue_capacity;
    size_t response_queue_capacity;
    size_t event_queue_capacity;
    size_t max_command_bytes;
    LitsnowStreamerCallback response_callback;
    LitsnowStreamerCallback event_callback;
    LitsnowStreamerFrameAvailableCallback frame_available_callback;
    LitsnowStreamerCursorCallback cursor_callback;
    void *user_data;
    const LitsnowStreamerVulkanDevice *vulkan_device;
    /* Packed Windows LUID bits. Zero selects the system default adapter. */
    uint64_t windows_adapter_luid;
} LitsnowStreamerConfig;

/*
 * Borrowed native objects from one live QRhi. The shell retains ownership.
 *
 * D3D11: device is ID3D11Device and queue is its immediate ID3D11DeviceContext.
 * Vulkan: instance, physical_device, device, queue, and queue_family_index are required.
 * enabled_capabilities describes support enabled on this logical device, not advertised by its
 * physical device. DMA-BUF import requires Vulkan 1.1 and enabled external-memory/fd/dma_buf/
 * drm_format_modifier extensions with their prerequisites. DMA-BUF buffer import instead requires
 * Vulkan 1.1 and enabled external-memory-fd, dma_buf, and queue_family_foreign extensions.
 * The image and buffer capability bits are independent. Unknown bits are rejected.
 * Metal: device is id<MTLDevice> and queue is id<MTLCommandQueue>.
 */
typedef struct LitsnowStreamerGraphicsContext {
    uint32_t version;
    size_t struct_size;
    uint32_t graphics_api;
    void *instance;
    void *physical_device;
    void *device;
    void *queue;
    uint32_t queue_family_index;
    uint32_t enabled_capabilities;
} LitsnowStreamerGraphicsContext;

/*
 * One shell-owned in-flight slot and the current QRhi native command buffer.
 * record_frame writes conversion/synchronization commands into this command stream; it never
 * creates, commits, submits, or waits for another command buffer.
 * Sharpness is 0..15 (default 10), denoise is 0..20 (default 0); both apply before MetalFX.
 */
typedef struct LitsnowStreamerRecordCommand {
    uint32_t version;
    size_t struct_size;
    void *command_buffer;
    uint32_t frame_slot;
    uint32_t upscale_width;
    uint32_t upscale_height;
    uint32_t upscale_sharpness;
    uint32_t upscale_denoise;
} LitsnowStreamerRecordCommand;

typedef struct LitsnowStreamerFrameInfo {
    uint32_t width;
    uint32_t height;
    uint64_t sequence;
    uint64_t presentation_time_ns;
    uint64_t sender_generation;
    uint64_t sender_scene_epoch;
    uint32_t sender_frame_index;
    uint32_t sender_timing_flags;
    uint32_t sender_capture_time_us;
    uint32_t sender_paced;
    uint64_t sender_presentation_time_us;
} LitsnowStreamerFrameInfo;

/*
 * One GPU texture populated by record_frame. texture_format identifies RGBA8, RGB10A2 or RGBA16F.
 * color_space identifies encoded SDR Rec.709, PQ Rec.2020 or HLG Rec.2020 RGB; it is independent
 * of texture precision. HDR is never published in RGBA8. On D3D
 * and Metal, resource is the native texture pointer encoded as uint64_t and resource_view is zero.
 * On Vulkan, resource is VkImage and resource_view is VkImageView. The producer owns both handles;
 * the frame token retains their backing slot until release.
 */
typedef struct LitsnowStreamerRecordedFrame {
    uint64_t resource;
    uint64_t resource_view;
    uint32_t graphics_api;
    uint32_t texture_format;
    uint32_t color_space;
    uint32_t width;
    uint32_t height;
    uint32_t frame_slot;
    uint64_t generation;
    uint64_t presentation_time_ns;
} LitsnowStreamerRecordedFrame;

typedef struct LitsnowStreamerPresentationConfig {
    uint32_t version;
    size_t struct_size;
    uint64_t generation;
    uint64_t scene_epoch;
    uint32_t active;
    uint32_t fps;
    uint32_t cloud_gsync;
    uint32_t feedback_mode;
    uint32_t sender_pacing;
} LitsnowStreamerPresentationConfig;

typedef struct LitsnowStreamerPresentationSample {
    uint32_t version;
    size_t struct_size;
    uint64_t generation;
    uint64_t scene_epoch;
    uint64_t presentation_time_ns;
    uint64_t render_duration_ns;
    uint64_t render_present_to_complete_ns;
    uint64_t completion_age_ns;
    uint64_t vsync_interval_ns;
    uint32_t completion_kind;
    uint32_t valid_fields;
} LitsnowStreamerPresentationSample;

#define LITSNOW_STREAMER_SDL_MAX_SOURCES 4u
#define LITSNOW_STREAMER_SONY_CONTACTS 2u
#define LITSNOW_STREAMER_SONY_SNAPSHOT_VERSION 1u

typedef struct LitsnowSdlDeviceClaim {
    uint8_t slot;
    uint8_t reserved[7];
    uint64_t incarnation;
    uint16_t vendor;
    uint16_t product;
} LitsnowSdlDeviceClaim;

typedef struct LitsnowSonySnapshot {
    uint32_t version;
    size_t struct_size;
    uint8_t slot;
    uint8_t touchpad_click;
    uint8_t reserved[2];
    uint64_t incarnation;
    uint16_t buttons;
    uint8_t left_trigger;
    uint8_t right_trigger;
    int16_t left_stick_x;
    int16_t left_stick_y;
    int16_t right_stick_x;
    int16_t right_stick_y;
    uint8_t contact_active[LITSNOW_STREAMER_SONY_CONTACTS];
    uint8_t reserved2[2];
    float contact_x[LITSNOW_STREAMER_SONY_CONTACTS];
    float contact_y[LITSNOW_STREAMER_SONY_CONTACTS];
    uint32_t reserved3;
    uint64_t observed_at_us;
} LitsnowSonySnapshot;

typedef enum LitsnowStreamerStatus {
    LITSNOW_STREAMER_OK = 0,
    LITSNOW_STREAMER_NULL_POINTER = 1,
    LITSNOW_STREAMER_INVALID_CONFIG = 2,
    LITSNOW_STREAMER_MESSAGE_TOO_LARGE = 3,
    LITSNOW_STREAMER_QUEUE_FULL = 4,
    LITSNOW_STREAMER_CLOSED = 5,
    LITSNOW_STREAMER_NO_FRAME = 6,
    LITSNOW_STREAMER_GRAPHICS_UNAVAILABLE = 7,
    LITSNOW_STREAMER_WRONG_THREAD = 8,
    LITSNOW_STREAMER_STALE_FRAME = 9,
    LITSNOW_STREAMER_RENDER_FAILED = 10,
    LITSNOW_STREAMER_SCENE_GRAPH_ACTIVE = 11,
    LITSNOW_STREAMER_FRAME_ALREADY_RECORDED = 12,
    LITSNOW_STREAMER_SONY_INACTIVE = 13,
    LITSNOW_STREAMER_SDL_CLAIM_REJECTED = 14,
    LITSNOW_STREAMER_GRAPHICS_UNSUPPORTED = 15,
    LITSNOW_STREAMER_PANIC = 255
} LitsnowStreamerStatus;

LitsnowStreamerStatus litsnow_streamer_get_presentation_config(
    const LitsnowStreamer *handle,
    LitsnowStreamerPresentationConfig *output);

LitsnowStreamerStatus litsnow_streamer_submit_presentation_sample(
    const LitsnowStreamer *handle,
    const LitsnowStreamerPresentationSample *sample);

LitsnowStreamerStatus litsnow_streamer_create(
    const LitsnowStreamerConfig *config,
    LitsnowStreamer **output);

LitsnowStreamerStatus litsnow_streamer_vulkan_device_create(
    LitsnowStreamerVulkanDevice **output);

LitsnowStreamerStatus litsnow_streamer_vulkan_device_info(
    const LitsnowStreamerVulkanDevice *handle,
    LitsnowStreamerVulkanDeviceInfo *output);

LitsnowStreamerStatus litsnow_streamer_vulkan_device_destroy(
    LitsnowStreamerVulkanDevice *handle);

/* Points the embedded file log at a UTF-8 path (rotating past 2 MiB).
 * The Qt shell passes its diagnostics native-streamer.log here so packaged
 * builds log the video pipeline without spawning the legacy child streamer.
 * Additive since ABI v3; safe to call more than once. Never fails streaming. */
LitsnowStreamerStatus litsnow_streamer_set_log_file(const char *path);

LitsnowStreamerStatus litsnow_streamer_send(
    const LitsnowStreamer *handle,
    const uint8_t *bytes,
    size_t length);

LitsnowStreamerStatus litsnow_streamer_submit_key(
    const LitsnowStreamer *handle,
    uint16_t virtual_key,
    uint16_t modifiers,
    bool pressed);

/* Copies nonempty strict UTF-8 without NUL or a terminator (at most MAX_TEXT_BYTES).
 * OK admits the entire paste locally, not a remote delivery acknowledgement.
 * Requires active capture and negotiated session input. One paste may be in flight.
 * Invalid/empty: INVALID_CONFIG; oversize: MESSAGE_TOO_LARGE; null: NULL_POINTER;
 * inactive/unavailable: CLOSED; occupied/full capture queue: QUEUE_FULL.
 * Pending text is discarded when capture or session input becomes unavailable. */
LitsnowStreamerStatus litsnow_streamer_submit_text(
    const LitsnowStreamer *handle,
    const uint8_t *text,
    size_t text_len);

LitsnowStreamerStatus litsnow_streamer_submit_mouse_relative(
    const LitsnowStreamer *handle,
    int16_t delta_x,
    int16_t delta_y);

LitsnowStreamerStatus litsnow_streamer_submit_mouse_absolute(
    const LitsnowStreamer *handle,
    uint16_t x,
    uint16_t y,
    uint16_t width,
    uint16_t height);

LitsnowStreamerStatus litsnow_streamer_submit_mouse_button(
    const LitsnowStreamer *handle,
    uint8_t button,
    bool pressed);

LitsnowStreamerStatus litsnow_streamer_submit_mouse_wheel(
    const LitsnowStreamer *handle,
    int16_t delta_x,
    int16_t delta_y);

LitsnowStreamerStatus litsnow_streamer_submit_gamepad(
    const LitsnowStreamer *handle,
    uint8_t controller_id,
    uint16_t bitmap,
    uint16_t buttons,
    uint8_t left_trigger,
    uint8_t right_trigger,
    int16_t left_stick_x,
    int16_t left_stick_y,
    int16_t right_stick_x,
    int16_t right_stick_y);

LitsnowStreamerStatus litsnow_streamer_replace_sdl_device_claims(
    const LitsnowStreamer *handle,
    const LitsnowSdlDeviceClaim *claims,
    size_t claim_count);

LitsnowStreamerStatus litsnow_streamer_submit_sony_snapshot(
    const LitsnowStreamer *handle,
    const LitsnowSonySnapshot *snapshot);

LitsnowStreamerStatus litsnow_streamer_replace_generic_hid_inventory(
    const LitsnowStreamer *handle,
    const LitsnowGenericHidInterface *interfaces,
    size_t count);

LitsnowStreamerStatus litsnow_streamer_submit_generic_hid_report(
    const LitsnowStreamer *handle,
    const LitsnowGenericHidReport *report);

LitsnowStreamerStatus litsnow_streamer_take_generic_hid_output(
    const LitsnowStreamer *handle,
    LitsnowGenericHidOutput *output);

LitsnowStreamerStatus litsnow_streamer_get_generic_hid_admissions(
    const LitsnowStreamer *handle,
    LitsnowGenericHidAdmissions *admissions);

LitsnowStreamerStatus litsnow_streamer_submit_local_action(
    const LitsnowStreamer *handle,
    uint32_t action);

LitsnowStreamerStatus litsnow_streamer_set_capture_active(
    const LitsnowStreamer *handle,
    bool active,
    bool relative_mouse,
    uintptr_t window_handle,
    bool *raw_input_active);

LitsnowStreamerStatus litsnow_streamer_set_graphics_context(
    const LitsnowStreamer *handle,
    const LitsnowStreamerGraphicsContext *context);

LitsnowStreamerStatus litsnow_streamer_acquire_latest_frame(
    const LitsnowStreamer *handle,
    LitsnowStreamerFrame **output,
    LitsnowStreamerFrameInfo *info);

/*
 * Call after QRhi has opened its frame and supplied the native command buffer, but BEFORE
 * QQuickRhiItem begins its render pass. The conversion may open its own offscreen pass or encode
 * barriers, which is invalid inside the item's pass. After this returns, import/sample output's
 * GPU texture in the QQuickRhiItem pass on the same command stream.
 */
LitsnowStreamerStatus litsnow_streamer_record_frame(
    const LitsnowStreamer *handle,
    const LitsnowStreamerFrame *frame,
    const LitsnowStreamerRecordCommand *command,
    LitsnowStreamerRecordedFrame *output);

LitsnowStreamerStatus litsnow_streamer_release_frame(LitsnowStreamerFrame *frame);

/*
 * Call from the render thread on session-generation changes and sceneGraphInvalidated/
 * releaseResources, after submitting/draining native commands and releasing frame tokens and Qt
 * imported wrappers. The borrowed device must still be live. RENDER_FAILED still invalidates the
 * context; WRONG_THREAD does not. Retained decoder/publisher references may outlive this call.
 */
LitsnowStreamerStatus litsnow_streamer_scene_graph_shutdown(
    const LitsnowStreamer *handle);

LitsnowStreamerStatus litsnow_streamer_destroy(LitsnowStreamer *handle);

#ifdef __cplusplus
}
#endif

#endif
