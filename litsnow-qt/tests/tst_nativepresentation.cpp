#include "streaming/NativeStreamRuntime.h"

#include <QTest>

namespace {
LitsnowStreamerStatus create(const LitsnowStreamerConfig *, LitsnowStreamer **output)
{
    *output = reinterpret_cast<LitsnowStreamer *>(new int(1));
    return LITSNOW_STREAMER_OK;
}

LitsnowStreamerStatus destroy(LitsnowStreamer *handle)
{
    delete reinterpret_cast<int *>(handle);
    return LITSNOW_STREAMER_OK;
}

LitsnowStreamerStatus send(const LitsnowStreamer *, const std::uint8_t *, std::size_t)
{
    return LITSNOW_STREAMER_OK;
}

NativeStreamRuntime::Api api()
{
    NativeStreamRuntime::Api result;
    result.create = &create;
    result.destroy = &destroy;
    result.send = &send;
    return result;
}
}

class NativePresentationTest : public QObject
{
    Q_OBJECT
private slots:
    void absentOrStoppedRuntimeCannotAdvertisePacing()
    {
        NativeStreamRuntime runtime(api());
        QVERIFY(!runtime.presentationConfig().active);
        QVERIFY(runtime.start());
        QVERIFY(!runtime.presentationConfig().active);
        LitsnowStreamerPresentationSample sample{};
        QCOMPARE(runtime.submitPresentationSample(sample), LITSNOW_STREAMER_CLOSED);
    }

    void readsTheNativeNegotiatedConfigWithoutParsingSessionJson()
    {
        auto native = api();
        native.getPresentationConfig = [](const LitsnowStreamer *, LitsnowStreamerPresentationConfig *config) {
            if (config->version != LITSNOW_STREAMER_PRESENTATION_VERSION
                    || config->struct_size != sizeof(*config)) return LITSNOW_STREAMER_INVALID_CONFIG;
            config->active = 1;
            config->generation = 41;
            config->scene_epoch = 3;
            config->fps = 120;
            config->cloud_gsync = 0;
            config->feedback_mode = 1;
            return LITSNOW_STREAMER_OK;
        };
        NativeStreamRuntime runtime(native);
        QVERIFY(runtime.start());
        const auto config = runtime.presentationConfig();
        QCOMPARE(config.generation, std::uint64_t(41));
        QCOMPARE(config.scene_epoch, std::uint64_t(3));
        QCOMPARE(config.fps, std::uint32_t(120));
        QCOMPARE(config.cloud_gsync, std::uint32_t(0));
        QCOMPARE(config.feedback_mode, std::uint32_t(1));
        QVERIFY(runtime.shutdown());
        QVERIFY(!runtime.presentationConfig().active);
    }

    void failureDoesNotLeakPartiallyFilledConfiguration()
    {
        auto native = api();
        native.getPresentationConfig = [](const LitsnowStreamer *, LitsnowStreamerPresentationConfig *config) {
            config->active = 1;
            config->cloud_gsync = 1;
            return LITSNOW_STREAMER_CLOSED;
        };
        NativeStreamRuntime runtime(native);
        QVERIFY(runtime.start());
        QVERIFY(!runtime.presentationConfig().active);
        QVERIFY(!runtime.presentationConfig().cloud_gsync);
    }

    void preservesFrameIdentityEpochAndTimingProvenance()
    {
        auto native = api();
        native.submitPresentationSample = [](const LitsnowStreamer *, const LitsnowStreamerPresentationSample *sample) {
            return sample->generation == 41 && sample->scene_epoch == 3
                    && sample->presentation_time_ns == 700 && sample->completion_age_ns == 900
                    && sample->render_duration_ns == 100 && sample->render_present_to_complete_ns == 200
                    && sample->vsync_interval_ns == 0
                    && sample->completion_kind == LITSNOW_STREAMER_PRESENTATION_PLATFORM_PRESENTED
                    && sample->valid_fields == LITSNOW_STREAMER_PRESENTATION_REQUIRED_FIELDS
                ? LITSNOW_STREAMER_OK : LITSNOW_STREAMER_INVALID_CONFIG;
        };
        NativeStreamRuntime runtime(native);
        QVERIFY(runtime.start());
        LitsnowStreamerPresentationSample sample{};
        sample.version = LITSNOW_STREAMER_PRESENTATION_VERSION;
        sample.struct_size = sizeof(sample);
        sample.generation = 41;
        sample.scene_epoch = 3;
        sample.presentation_time_ns = 700;
        sample.render_duration_ns = 100;
        sample.render_present_to_complete_ns = 200;
        sample.completion_age_ns = 900;
        sample.completion_kind = LITSNOW_STREAMER_PRESENTATION_PLATFORM_PRESENTED;
        sample.valid_fields = LITSNOW_STREAMER_PRESENTATION_REQUIRED_FIELDS;
        QCOMPARE(runtime.submitPresentationSample(sample), LITSNOW_STREAMER_OK);
        QVERIFY(runtime.shutdown());
        QCOMPARE(runtime.submitPresentationSample(sample), LITSNOW_STREAMER_CLOSED);
    }

    void deferredRecordingKeepsTheAcquiredFrameAndSenderMetadata()
    {
        static int nextFrame;
        static int recordedFrame;
        static bool mismatch;
        nextFrame = 1;
        recordedFrame = 0;
        mismatch = false;
        auto native = api();
        native.acquireLatestFrame = [](const LitsnowStreamer *, LitsnowStreamerFrame **frame,
                                       LitsnowStreamerFrameInfo *info) {
            const auto index = nextFrame++;
            *frame = reinterpret_cast<LitsnowStreamerFrame *>(new int(index));
            *info = {};
            info->width = 1920;
            info->height = 1080;
            info->sequence = index;
            info->presentation_time_ns = std::uint64_t(index) * 1000;
            info->sender_generation = 41;
            info->sender_scene_epoch = 3;
            info->sender_frame_index = index;
            info->sender_timing_flags = LITSNOW_STREAMER_FRAME_TIMING_CAPTURE
                | LITSNOW_STREAMER_FRAME_TIMING_PACED | LITSNOW_STREAMER_FRAME_TIMING_PRESENTATION;
            info->sender_capture_time_us = 555;
            info->sender_paced = 0xff;
            info->sender_presentation_time_us = 999;
            return LITSNOW_STREAMER_OK;
        };
        native.recordFrame = [](const LitsnowStreamer *, const LitsnowStreamerFrame *frame,
                                 const LitsnowStreamerRecordCommand *,
                                 LitsnowStreamerRecordedFrame *output) {
            recordedFrame = *reinterpret_cast<const int *>(frame);
            *output = {};
            output->width = 1920;
            output->height = 1080;
            output->presentation_time_ns = std::uint64_t(recordedFrame) * 1000;
            if (mismatch) output->presentation_time_ns++;
            return LITSNOW_STREAMER_OK;
        };
        native.releaseFrame = [](LitsnowStreamerFrame *frame) {
            delete reinterpret_cast<int *>(frame);
            return LITSNOW_STREAMER_OK;
        };
        NativeStreamRuntime runtime(native);
        QVERIFY(runtime.start());
        LitsnowStreamerFrameInfo firstInfo{}, secondInfo{};
        LitsnowStreamerFrame *first = nullptr;
        LitsnowStreamerFrame *second = nullptr;
        QCOMPARE(runtime.acquireFrame(&firstInfo, &first), LITSNOW_STREAMER_OK);
        QCOMPARE(runtime.acquireFrame(&secondInfo, &second), LITSNOW_STREAMER_OK);
        QCOMPARE(recordedFrame, 0);
        LitsnowStreamerRecordCommand command{};
        command.version = LITSNOW_STREAMER_RENDER_COMMAND_VERSION;
        command.struct_size = sizeof(command);
        LitsnowStreamerRecordedFrame recorded{};
        QCOMPARE(runtime.recordFrame(first, command, &firstInfo, &recorded), LITSNOW_STREAMER_OK);
        QCOMPARE(recordedFrame, 1);
        QCOMPARE(firstInfo.presentation_time_ns, std::uint64_t(1000));
        QCOMPARE(firstInfo.sender_frame_index, std::uint32_t(1));
        QCOMPARE(firstInfo.sender_capture_time_us, std::uint32_t(555));
        QCOMPARE(firstInfo.sender_presentation_time_us, std::uint64_t(999));
        QCOMPARE(firstInfo.sender_paced, std::uint32_t(0xff));
        QCOMPARE(runtime.releaseFrame(first), LITSNOW_STREAMER_OK);
        mismatch = true;
        QCOMPARE(runtime.recordFrame(second, command, &secondInfo, &recorded), LITSNOW_STREAMER_OK);
        QCOMPARE(secondInfo.presentation_time_ns, std::uint64_t(2001));
        QCOMPARE(secondInfo.sender_timing_flags, std::uint32_t(0));
        QCOMPARE(secondInfo.sender_generation, std::uint64_t(0));
        QCOMPARE(runtime.releaseFrame(second), LITSNOW_STREAMER_OK);
        QCOMPARE(runtime.acquireFrame(&secondInfo, &second), LITSNOW_STREAMER_OK);
        QVERIFY(runtime.shutdown());
        QCOMPARE(runtime.recordFrame(second, command, &secondInfo, &recorded), LITSNOW_STREAMER_CLOSED);
        QCOMPARE(runtime.releaseFrame(second), LITSNOW_STREAMER_OK);
    }
};

QTEST_GUILESS_MAIN(NativePresentationTest)
#include "tst_nativepresentation.moc"
