import {
  TiRtc,
  TiRtcAudioChannelCount,
  TiRtcAudioCodec,
  TiRtcAudioAgcLevel,
  TiRtcAudioInput,
  TiRtcAudioInputOptions,
  TiRtcAudioAnsLevel,
  TiRtcAudioOutput,
  TiRtcAudioOutputAttachOptions,
  TiRtcAudioOutputOptions,
  TiRtcAudioOutputState,
  TiRtcAudioSampleRate,
  TiRtcCameraFacing,
  TiRtcConn,
  TiRtcConnConnectOptions,
  TiRtcConnService,
  TiRtcConnServiceConfig,
  TiRtcConnState,
  TiRtcInputAttachOptions,
  TiRtcInputDetachOptions,
  TiRtcInputState,
  TiRtcLogging,
  TiRtcOutputBufferStrategy,
  TiRtcVideoCodec,
  TiRtcVideoDecoderPreference,
  TiRtcVideoEncoderPreference,
  TiRtcVideoFrameRate,
  TiRtcVideoInput,
  TiRtcVideoInputOptions,
  TiRtcVideoOutput,
  TiRtcVideoOutputAttachOptions,
  TiRtcVideoOutputOptions,
  TiRtcVideoRenderSize,
  TiRtcVideoOutputState,
} from 'tirtc-av/Index';

@Entry
@Component
struct Index {
  private conn: TiRtcConn = new TiRtcConn();
  private service: TiRtcConnService = new TiRtcConnService({ deviceId: 'fixture-device', deviceSecretKey: 'fixture-secret' });
  private audioInput: TiRtcAudioInput = new TiRtcAudioInput();
  private videoInput: TiRtcVideoInput = new TiRtcVideoInput();
  private audioOutput: TiRtcAudioOutput = new TiRtcAudioOutput();
  private videoOutput: TiRtcVideoOutput = new TiRtcVideoOutput();
  private connState: TiRtcConnState = TiRtcConnState.idle;
  private inputState: TiRtcInputState = TiRtcInputState.idle;
  private audioState: TiRtcAudioOutputState = TiRtcAudioOutputState.idle;
  private videoState: TiRtcVideoOutputState = TiRtcVideoOutputState.idle;
  private lastRenderSize: TiRtcVideoRenderSize = { width: 0, height: 0 };
  private errorLabel: string = TiRtc.formatError(0);

  aboutToAppear(): void {
    this.conn.onStateChanged = (state: TiRtcConnState): void => {
      this.connState = state;
    };
    this.conn.onCommand = (_command: number, _payload: Uint8Array): void => {};
    this.conn.onStreamMessage = (_streamId: number, _timestampMs: number, _payload: Uint8Array): void => {};
    this.service.onConnected = (_connection: TiRtcConn): void => {};
    this.service.onError = (code: number, message?: string): void => {
      this.errorLabel = `${TiRtc.formatError(code)}:${message ?? ''}`;
    };
    this.audioInput.onStateChanged = (state: TiRtcInputState): void => {
      this.inputState = state;
    };
    this.videoInput.onStateChanged = (state: TiRtcInputState): void => {
      this.inputState = state;
    };
    this.videoInput.onActualConfigChanged = (size: TiRtcVideoRenderSize, fps: number): void => {
      this.lastRenderSize = size;
      this.errorLabel = `${fps}`;
    };
    this.audioOutput.onStateChanged = (state: TiRtcAudioOutputState): void => {
      this.audioState = state;
    };
    this.audioOutput.onError = (code: number): void => {
      this.errorLabel = TiRtc.errorToString(code);
    };
    this.videoOutput.onStateChanged = (state: TiRtcVideoOutputState): void => {
      this.videoState = state;
    };
    this.videoOutput.onRenderSizeChanged = (size: TiRtcVideoRenderSize): void => {
      this.lastRenderSize = size;
    };
    this.videoOutput.onError = (code: number, message?: string): void => {
      this.errorLabel = `${TiRtc.formatError(code)}:${message ?? ''}`;
    };
  }

  aboutToDisappear(): void {
    this.conn.dispose();
    this.service.dispose();
    this.audioInput.dispose();
    this.videoInput.dispose();
    this.audioOutput.dispose();
    this.videoOutput.dispose();
  }

  private exercisePublicSurface(): void {
    const connectOptions: TiRtcConnConnectOptions = { remoteId: 'fixture', token: 'token' };
    const audioOptions: TiRtcAudioOutputOptions = {
      volumePercent: 100,
      agcLevel: TiRtcAudioAgcLevel.disabled,
      ansLevel: TiRtcAudioAnsLevel.disabled,
      bufferStrategy: TiRtcOutputBufferStrategy.automatic,
      maxBufferWatermarkMs: 0,
    };
    const videoOptions: TiRtcVideoOutputOptions = {
      decoderPreference: TiRtcVideoDecoderPreference.auto,
      bufferStrategy: TiRtcOutputBufferStrategy.noBuffer,
      maxBufferWatermarkMs: 0,
    };
    const serviceConfig: TiRtcConnServiceConfig = { deviceId: 'fixture-device', deviceSecretKey: 'fixture-secret' };
    const audioInputOptions: TiRtcAudioInputOptions = {
      codec: TiRtcAudioCodec.g711a,
      sampleRate: TiRtcAudioSampleRate.rate16k,
      channels: TiRtcAudioChannelCount.mono,
      aecMode: 0,
      agcLevel: TiRtcAudioAgcLevel.disabled,
      ansLevel: TiRtcAudioAnsLevel.disabled,
    };
    const videoInputOptions: TiRtcVideoInputOptions = {
      codec: TiRtcVideoCodec.h264,
      width: 640,
      height: 480,
      frameRate: TiRtcVideoFrameRate.fps15,
      bitrateKbps: 0,
      cameraFacing: TiRtcCameraFacing.front,
      encoderPreference: TiRtcVideoEncoderPreference.auto,
    };
    const audioAttach: TiRtcAudioOutputAttachOptions = { connection: this.conn, streamId: 10 };
    const videoAttach: TiRtcVideoOutputAttachOptions = { connection: this.conn, streamId: 11 };
    const inputAttach: TiRtcInputAttachOptions = { connection: this.conn, streamId: 10 };
    const inputDetach: TiRtcInputDetachOptions = { connection: this.conn };
    this.service = new TiRtcConnService(serviceConfig);
    this.service.start();
    this.service.stop();
    this.conn.connect(connectOptions);
    this.conn.sendCommand(0x00010000, new Uint8Array(0));
    this.conn.sendStreamMessage(11, 0, new Uint8Array(1));
    this.conn.subscribeAudio(10);
    this.conn.subscribeVideo(11);
    this.conn.requestKeyFrame(11);
    this.conn.unsubscribeAudio(10);
    this.conn.unsubscribeVideo(11);
    this.audioOutput.configure(audioOptions);
    this.audioOutput.attach(audioAttach);
    this.audioOutput.detach();
    this.audioOutput.getMetricsSnapshot();
    this.audioOutput.getDebugSnapshot();
    this.videoOutput.setOptions(videoOptions);
    this.videoOutput.bindSurfaceId(BigInt(1));
    this.videoOutput.attach(videoAttach);
    this.videoOutput.detach();
    this.videoOutput.unbindSurface();
    this.videoOutput.getMetricsSnapshot();
    this.videoOutput.getDebugSnapshot();
    this.audioInput.setOptions(audioInputOptions);
    this.audioInput.start();
    this.audioInput.attach(inputAttach);
    this.audioInput.detach(inputDetach);
    this.audioInput.stop();
    this.videoInput.setOptions(videoInputOptions);
    this.videoInput.bindPreviewSurfaceId(BigInt(2));
    this.videoInput.start();
    this.videoInput.attach({ connection: this.conn, streamId: 11 });
    this.videoInput.detach(inputDetach);
    this.videoInput.unbindPreviewSurface();
    this.videoInput.stop();
    TiRtcLogging.d('fixture', 'debug');
    TiRtcLogging.i('fixture', 'info');
    TiRtcLogging.w('fixture', 'warn');
    TiRtcLogging.e('fixture', 'error');
    TiRtcLogging.upload();
    this.errorLabel = `${this.errorLabel}:${this.lastRenderSize.width}`;
  }

  build() {
    Column() {
      Text(`${this.connState}:${this.inputState}:${this.audioState}:${this.videoState}`)
        .fontSize(16)
      Button('exercise')
        .onClick(() => {
          this.exercisePublicSurface();
        })
    }
    .width('100%')
    .height('100%')
  }
}
