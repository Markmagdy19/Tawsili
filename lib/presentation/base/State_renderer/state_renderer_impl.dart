
import 'package:tawsilii/presentation/base/State_renderer/state_renderer.dart';


abstract class FlowState {
  StateRendererType getStateRendererType();

  String getMessage();
}