import '../models/snake_segment.dart';
import '../models/snake_types.dart';

class SnakeSpriteCatalog {
  const SnakeSpriteCatalog({
    this.head = 'assets/design/snake_head.png',
    this.straight = 'assets/design/snake_body_straight.png',
    this.corner = 'assets/design/snake_body_corner.png',
    this.tail = 'assets/design/snake_tail.png',
    this.glideSheet = 'assets/design/snake_glide_spritesheet_4x1.png',
  });

  final String head;
  final String straight;
  final String corner;
  final String tail;
  final String glideSheet;

  String glideFrame(int frame) {
    final safeFrame = frame.clamp(1, 4).toInt();
    return 'assets/design/snake_glide_frame_$safeFrame.png';
  }

  String resolve(SnakeSegment segment) {
    return switch (segment.type) {
      SnakeSegmentType.head => head,
      SnakeSegmentType.tail => tail,
      SnakeSegmentType.body =>
        segment.shape == SnakeSegmentShape.corner ? corner : straight,
    };
  }

  double resolveRotation(SnakeSegment segment) {
    if (segment.type == SnakeSegmentType.head) {
      return switch (segment.orientation) {
        SnakeOrientation.up => -3.141592653589793,
        SnakeOrientation.down => 0,
        SnakeOrientation.left => -1.5707963267948966,
        SnakeOrientation.right => 1.5707963267948966,
      };
    }

    if (segment.shape == SnakeSegmentShape.straightVertical) {
      return 0;
    }
    if (segment.shape == SnakeSegmentShape.straightHorizontal) {
      return 1.5707963267948966;
    }

    return switch (segment.orientation) {
      SnakeOrientation.up => 0,
      SnakeOrientation.down => 3.141592653589793,
      SnakeOrientation.left => -1.5707963267948966,
      SnakeOrientation.right => 1.5707963267948966,
    };
  }
}
