import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import '../providers.dart';

class QuestionScreen extends ConsumerStatefulWidget {
  const QuestionScreen({super.key});

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends ConsumerState<QuestionScreen> {
  final _answerCtrl = TextEditingController();

  /// Audio
  final AudioRecorder _recorder = AudioRecorder();
  final RecorderController _waveRecorder = RecorderController();
  bool _isRecordingAudio = false;
  bool _hasAudio = false;

  /// Video
  CameraController? _cameraController;
  XFile? _videoFile;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  @override
  void dispose() {
    _recorder.dispose();
    _waveRecorder.dispose();
    _cameraController?.dispose();
    _answerCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    await Permission.microphone.request();
    await Permission.camera.request();
  }


  Future<void> _startAudio() async {
    if (!await _recorder.hasPermission()) return;

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/answer_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );

// Start waveform recording
    await _waveRecorder.record(path: path);

    setState(() {
      _isRecordingAudio = true;
      _hasAudio = false;
    });
  }

  Future<void> _stopAudio() async {
    final path = await _recorder.stop();
    await _waveRecorder.stop();


    setState(() {
      _isRecordingAudio = false;
      _hasAudio = path != null;
    });

    if (path != null) {
      ref.read(questionAnswerProvider.notifier).state = path;
    }
  }

  Future<void> _deleteAudio() async {
    final stored = ref.read(questionAnswerProvider);
    if (stored is String && File(stored).existsSync()) {
      await File(stored).delete();
    }
    ref.read(questionAnswerProvider.notifier).state = "";
    setState(() => _hasAudio = false);
  }

  // ---------------------- VIDEO ---------------------- //

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    _cameraController = CameraController(cameras.first, ResolutionPreset.medium, enableAudio: true);
    await _cameraController!.initialize();
    setState(() {});
  }

  Future<void> _startVideo() async {
    if (_cameraController == null) await _initCamera();
    await _cameraController!.startVideoRecording();
    setState(() {});
  }

  Future<void> _stopVideo() async {
    if (_cameraController == null) return;
    final file = await _cameraController!.stopVideoRecording();
    setState(() => _videoFile = file);
  }

  Future<void> _deleteVideo() async {
    if (_videoFile != null && File(_videoFile!.path).existsSync()) {
      await File(_videoFile!.path).delete();
    }
    setState(() => _videoFile = null);
  }

  // ---------------------- UI ---------------------- //

  @override
  Widget build(BuildContext context) {
    final selectedExperiences = ref.watch(selectedIdsProvider);

    return Scaffold(
      appBar: AppBar(title: Center(child: const Text("Onboarding Questions"))),
      body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text("Selected Experiences: ${selectedExperiences.join(", ")}"),
        
              const SizedBox(height: 20),
        
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text(
                    "Why do you want to host with us?",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
        
        
              TextField(
                controller: _answerCtrl,
                maxLines: 5,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Why do you want to host?",
                ),
                onChanged: (v) =>
                ref.read(questionAnswerProvider.notifier).state = v,
              ),
        
              const SizedBox(height: 20),
        
              // AUDIO BUTTONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isRecordingAudio ? null : _startAudio,
                    icon: const Icon(Icons.mic),
                    label: const Text("Record"),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isRecordingAudio ? _stopAudio : null,
                    icon: const Icon(Icons.stop),
                    label: const Text("Stop"),
                  ),
                  ElevatedButton.icon(
                    onPressed: _hasAudio ? _deleteAudio : null,
                    icon: const Icon(Icons.delete),
                    label: const Text("Delete"),
                  ),
                ],
              ),
        
              if (_isRecordingAudio || _hasAudio) ...[
                const SizedBox(height: 12),
                AudioWaveforms(
                  size: const Size(double.infinity, 80),
                  recorderController: _waveRecorder,
                  enableGesture: false,
                ),
              ],
        
              // const Spacer(),
        
              // VIDEO BUTTONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: (_cameraController == null ||
                        !_cameraController!.value.isRecordingVideo)
                        ? _startVideo
                        : null,
                    icon: const Icon(Icons.videocam),
                    label: const Text("Record Video"),
                  ),
                  ElevatedButton.icon(
                    onPressed: _cameraController?.value.isRecordingVideo == true
                        ? _stopVideo
                        : null,
                    icon: const Icon(Icons.stop),
                    label: const Text("Stop"),
                  ),
                  ElevatedButton.icon(
                    onPressed: _videoFile != null ? _deleteVideo : null,
                    icon: const Icon(Icons.delete),
                    label: const Text("Delete"),
                  ),
                ],
              ),
        
              if (_videoFile != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text("Video Saved: ${_videoFile!.path}"),
                ),
            ],
          ),
        ),

    );
  }
}
