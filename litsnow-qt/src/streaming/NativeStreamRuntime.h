#pragma once

#include "litsnow_streamer_ffi.h"
#include "input/SdlDeviceClaim.h"
#include "input/GenericHidWire.h"

#include <QByteArray>
#include <QJsonObject>
#include <QImage>
#include <QObject>
#include <QSize>
#include <QString>

#include <cstddef>
#include <cstdint>
#include <memory>

class NativeStreamRuntime final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)
    Q_PROPERTY(bool streaming READ streaming NOTIFY streamingChanged)
    Q_PROPERTY(QString lastError READ lastError NOTIFY lastErrorChanged)

public:
    struct Api {
        using Create = LitsnowStreamerStatus (*)(const LitsnowStreamerConfig *,
                                                  LitsnowStreamer **);
        using SetLogFile = LitsnowStreamerStatus (*)(const char *);
        using Send = LitsnowStreamerStatus (*)(const LitsnowStreamer *,
                                                const std::uint8_t *, std::size_t);
        using Destroy = LitsnowStreamerStatus (*)(LitsnowStreamer *);
        using SetGraphicsContext = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, const LitsnowStreamerGraphicsContext *);
        using AcquireLatestFrame = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, LitsnowStreamerFrame **, LitsnowStreamerFrameInfo *);
        using RecordFrame = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, const LitsnowStreamerFrame *,
            const LitsnowStreamerRecordCommand *, LitsnowStreamerRecordedFrame *);
        using ReleaseFrame = LitsnowStreamerStatus (*)(LitsnowStreamerFrame *);
        using SceneGraphShutdown = LitsnowStreamerStatus (*)(const LitsnowStreamer *);
        using SubmitKey = LitsnowStreamerStatus (*)(const LitsnowStreamer *, std::uint16_t,
                                                     std::uint16_t, bool);
        using SubmitMouseRelative = LitsnowStreamerStatus (*)(const LitsnowStreamer *,
                                                               std::int16_t, std::int16_t);
        using SubmitMouseAbsolute = LitsnowStreamerStatus (*)(const LitsnowStreamer *,
                                                               std::uint16_t, std::uint16_t,
                                                               std::uint16_t, std::uint16_t);
        using SubmitMouseButton = LitsnowStreamerStatus (*)(const LitsnowStreamer *,
                                                             std::uint8_t, bool);
        using SubmitMouseWheel = LitsnowStreamerStatus (*)(const LitsnowStreamer *,
                                                            std::int16_t, std::int16_t);
        using SubmitGamepad = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, std::uint8_t, std::uint16_t, std::uint16_t,
            std::uint8_t, std::uint8_t, std::int16_t, std::int16_t, std::int16_t,
            std::int16_t);
        using SubmitLocalAction = LitsnowStreamerStatus (*)(const LitsnowStreamer *,
                                                             std::uint32_t);
        using SetCaptureActive = LitsnowStreamerStatus (*)(const LitsnowStreamer *, bool,
                                                            bool, std::uintptr_t, bool *);
        using ReplaceSdlDeviceClaims = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, const LitsnowSdlDeviceClaim *, std::size_t);
        using SubmitSonySnapshot = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, const LitsnowSonySnapshot *);
        using ReplaceGenericHidInventory = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, const LitsnowGenericHidInterface *, std::size_t);
        using SubmitGenericHidReport = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, const LitsnowGenericHidReport *);
        using TakeGenericHidOutput = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, LitsnowGenericHidOutput *);
        using GetGenericHidAdmissions = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, LitsnowGenericHidAdmissions *);
        using GetPresentationConfig = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, LitsnowStreamerPresentationConfig *);
        using SubmitPresentationSample = LitsnowStreamerStatus (*)(
            const LitsnowStreamer *, const LitsnowStreamerPresentationSample *);

        Create create = nullptr;
        Send send = nullptr;
        Destroy destroy = nullptr;
        SetGraphicsContext setGraphicsContext = nullptr;
        AcquireLatestFrame acquireLatestFrame = nullptr;
        RecordFrame recordFrame = nullptr;
        ReleaseFrame releaseFrame = nullptr;
        SceneGraphShutdown sceneGraphShutdown = nullptr;
        SubmitKey submitKey = nullptr;
        SubmitMouseRelative submitMouseRelative = nullptr;
        SubmitMouseAbsolute submitMouseAbsolute = nullptr;
        SubmitMouseButton submitMouseButton = nullptr;
        SubmitMouseWheel submitMouseWheel = nullptr;
        SubmitGamepad submitGamepad = nullptr;
        SubmitLocalAction submitLocalAction = nullptr;
        SetCaptureActive setCaptureActive = nullptr;
        ReplaceSdlDeviceClaims replaceSdlDeviceClaims = nullptr;
        SubmitSonySnapshot submitSonySnapshot = nullptr;
        SetLogFile setLogFile = nullptr;
        Send submitText = nullptr;
        ReplaceGenericHidInventory replaceGenericHidInventory = nullptr;
        SubmitGenericHidReport submitGenericHidReport = nullptr;
        TakeGenericHidOutput takeGenericHidOutput = nullptr;
        GetGenericHidAdmissions getGenericHidAdmissions = nullptr;
        GetPresentationConfig getPresentationConfig = nullptr;
        SubmitPresentationSample submitPresentationSample = nullptr;
    };

    static constexpr int DefaultShutdownTimeoutMs = 1'500;
    static constexpr qsizetype MaximumCallbackBytes = 1024 * 1024;
    static constexpr qsizetype MaximumPendingCallbacks = 512;
    static constexpr qsizetype TerminalCallbackReserve = 16;

    static void initializeDiagnostics(Api::SetLogFile setLogFile = &litsnow_streamer_set_log_file);

    explicit NativeStreamRuntime(QObject *parent = nullptr,
                                 const LitsnowStreamerVulkanDevice *vulkanDevice = nullptr,
                                 quint64 windowsAdapterLuid = 0);
    explicit NativeStreamRuntime(Api api, QObject *parent = nullptr,
                                 const LitsnowStreamerVulkanDevice *vulkanDevice = nullptr,
                                 quint64 windowsAdapterLuid = 0);
    ~NativeStreamRuntime() override;

    [[nodiscard]] bool running() const;
    [[nodiscard]] bool streaming() const;
    [[nodiscard]] QString lastError() const;
    [[nodiscard]] quint64 presentationGeneration() const;
    [[nodiscard]] bool presentationAllowed() const;
    [[nodiscard]] LitsnowStreamerPresentationConfig presentationConfig() const;
    LitsnowStreamerStatus submitPresentationSample(const LitsnowStreamerPresentationSample &sample);
    bool requestScreenshot();
    quint64 takeScreenshotRequest();
    void completeScreenshot(quint64 request, QImage image);
    [[nodiscard]] QSize decodedDisplaySize() const;
    struct UpstreamProgress
    {
        bool stalled = false;
        bool hasDecodeTimings = false;
        quint64 decodeEpoch = 0;
        quint64 decodedOutputsTotal = 0;
    };
    [[nodiscard]] UpstreamProgress upstreamProgress() const;
    [[nodiscard]] bool inputAllowed() const;
    [[nodiscard]] bool serverCursorComposited() const;
    [[nodiscard]] bool defaultRelativeMouse() const;
    [[nodiscard]] const LitsnowStreamerVulkanDevice *vulkanDevice() const;
    enum class PresentationFailure { Recoverable, Unsupported };
    void logRenderDiagnostic(const QString &detail);
    // Called at most once per presentation failure from the scene-graph thread.
    void reportPresentationError(const QString &message);
    void reportPresentationError(const QString &message, quint64 generation,
                                 PresentationFailure failure = PresentationFailure::Recoverable);

    Q_INVOKABLE bool start();
    Q_INVOKABLE bool send(const QJsonObject &command);
    bool sendBytes(const QByteArray &command);
    Q_INVOKABLE bool shutdown(int timeoutMs = DefaultShutdownTimeoutMs);

    LitsnowStreamerStatus setGraphicsContext(
        const LitsnowStreamerGraphicsContext &context);
    LitsnowStreamerStatus acquireFrame(LitsnowStreamerFrameInfo *info,
                                      LitsnowStreamerFrame **frame);
    LitsnowStreamerStatus recordFrame(LitsnowStreamerFrame *frame,
        const LitsnowStreamerRecordCommand &command, LitsnowStreamerFrameInfo *info,
        LitsnowStreamerRecordedFrame *recorded);
    LitsnowStreamerStatus recordLatestFrame(
        const LitsnowStreamerRecordCommand &command,
        LitsnowStreamerFrameInfo *info,
        LitsnowStreamerRecordedFrame *recorded,
        LitsnowStreamerFrame **frame);
    LitsnowStreamerStatus releaseFrame(LitsnowStreamerFrame *frame);
    LitsnowStreamerStatus sceneGraphShutdown();
    LitsnowStreamerStatus submitKey(std::uint16_t virtualKey, std::uint16_t modifiers,
                                    bool pressed);
    LitsnowStreamerStatus submitText(const QByteArray &text);
    LitsnowStreamerStatus submitMouseRelative(std::int16_t deltaX, std::int16_t deltaY);
    LitsnowStreamerStatus submitMouseAbsolute(std::uint16_t x, std::uint16_t y,
                                              std::uint16_t width, std::uint16_t height);
    LitsnowStreamerStatus submitMouseButton(std::uint8_t button, bool pressed);
    LitsnowStreamerStatus submitMouseWheel(std::int16_t deltaX, std::int16_t deltaY);
    LitsnowStreamerStatus submitGamepad(std::uint8_t controllerId, std::uint16_t bitmap,
                                        std::uint16_t buttons, std::uint8_t leftTrigger,
                                        std::uint8_t rightTrigger, std::int16_t leftStickX,
                                        std::int16_t leftStickY, std::int16_t rightStickX,
                                        std::int16_t rightStickY);
    LitsnowStreamerStatus submitLocalAction(std::uint32_t action);
    LitsnowStreamerStatus setCaptureActive(bool active, bool relativeMouse,
                                           std::uintptr_t windowHandle,
                                           bool *rawInputActive);
    LitsnowStreamerStatus replaceSdlDeviceClaims(const QList<SdlDeviceClaim> &claims);
    LitsnowStreamerStatus submitSonySnapshot(const LitsnowSonySnapshot &snapshot);
    LitsnowStreamerStatus replaceGenericHidInventory(const QList<GenericHidDeviceClaim> &claims);
    LitsnowStreamerStatus submitGenericHidReport(const GenericHidReport &report);

signals:
    void screenshotReady(const QImage &image);
    void inputCaptureReset();
    void inputAllowedChanged();
    void presentationError(const QString &message, const QString &errorCode);
    void runningChanged();
    void streamingChanged();
    void lastErrorChanged();
    void responseReceived(const QJsonObject &response);
    void eventReceived(const QJsonObject &event);
    void sessionTimerReceived(quint8 timerType, quint32 secondsLeft, bool active);
    void frameAvailable();
    void decodedDisplaySizeChanged(const QSize &size, quint64 generation);
    void cursorUpdated(const QByteArray &bytes);
    void cursorCaptureChanged(bool composited);
    void cursorStateReset();
    void controllerRumbleRequested(quint8 controllerId, quint16 lowFrequency,
                                   quint16 highFrequency, quint32 durationMs,
                                   quint64 sourceIncarnation);
    void controllerRumbleStopped();
    void genericHidOutputRequested(const GenericHidReport &report);
    void genericHidOutputStopped();
    void genericHidAdmissionChanged(quint8 slot, quint64 incarnation, GenericHidAdmission admission);
    void genericHidAdmissionsReset();
    void callbacksDropped(int count);

private:
    struct CallbackState;
    struct Private;

    static void responseCallback(const std::uint8_t *bytes, std::size_t length,
                                 void *userData);
    static void eventCallback(const std::uint8_t *bytes, std::size_t length,
                              void *userData);
    static void frameAvailableCallback(void *userData);
    static void cursorCallback(const std::uint8_t *startId, std::size_t startIdLength,
                               const std::uint8_t *bytes, std::size_t length,
                               void *userData);
    static void enqueueCallback(CallbackState *state, const std::uint8_t *bytes,
                                std::size_t length, bool event);
    static void enqueueFrameAvailable(CallbackState *state);
    static void scheduleDrain(const std::shared_ptr<CallbackState> &state);
    void drainCallbacks(const std::shared_ptr<CallbackState> &state);
    void setLastError(const QString &error);
    void invalidatePresentation();
    void publishDecodedDisplaySize(const QSize &size, quint64 generation);
    void resetInputCapture();
    void updateGenericHidOutputPolling();
    void pollGenericHidAdmissions();
    void setStreaming(bool streaming);

    std::unique_ptr<Private> d;
};
