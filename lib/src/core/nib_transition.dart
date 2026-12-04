import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../physics/spring_description.dart';

/// Whether a [NibTransition] is driven by curve-based tweening or by spring
/// physics.
enum NibTransitionType {
  /// Animated over a fixed [NibTransition.duration] using
  /// [NibTransition.curve].
  tween,

  /// Animated by [NibTransition.spring] via [SpringSolver]. The
  /// [NibTransition.duration] and [NibTransition.curve] are ignored.
  spring,
}

/// Describes how a [NibMotion] animation should run: either a curve-based
/// tween with a fixed [duration], or real spring physics via [spring].
@immutable
class NibTransition {
  /// Creates a transition.
  ///
  /// If [spring] is provided, the transition runs as
  /// [NibTransitionType.spring] and [duration]/[curve] are ignored.
  /// Otherwise it runs as [NibTransitionType.tween] using [duration] and
  /// [curve].
  const NibTransition({
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
    this.delay = Duration.zero,
    this.spring,
    this.staggerChildren = Duration.zero,
    this.delayChildren = Duration.zero,
  });

  /// A spring-driven transition using [spring] (for instance a `NibSpring`
  /// token): `NibTransition.of(NibSpring.smooth)`.
  ///
  /// Equivalent to `NibTransition(spring: spring)` and to the
  /// `spring.transition` extension.
  static NibTransition of(NibSpringDescription spring) =>
      NibTransition(spring: spring);

  /// A spring transition described by how it should feel: [duration] is the
  /// perceptual settling time and [bounce] is `-1..1` (`0` = no overshoot).
  /// See [NibSpringDescription.fromDuration].
  factory NibTransition.springWith({
    Duration duration = const Duration(milliseconds: 500),
    double bounce = 0.0,
    Duration delay = Duration.zero,
  }) => NibTransition(
    spring: NibSpringDescription.fromDuration(
      duration: duration,
      bounce: bounce,
    ),
    delay: delay,
  );

  /// A gentle spring transition (see [NibSpringDescription.gentle]).
  static const NibTransition springGentle = NibTransition(
    spring: NibSpringDescription.gentle,
  );

  /// A snappy spring transition (see [NibSpringDescription.snappy]).
  static const NibTransition springSnappy = NibTransition(
    spring: NibSpringDescription.snappy,
  );

  /// A wobbly spring transition (see [NibSpringDescription.wobbly]).
  static const NibTransition springWobbly = NibTransition(
    spring: NibSpringDescription.wobbly,
  );

  /// How long a [NibTransitionType.tween] animation takes. Ignored for
  /// [NibTransitionType.spring].
  final Duration duration;

  /// The easing curve for a [NibTransitionType.tween] animation. Ignored for
  /// [NibTransitionType.spring].
  final Curve curve;

  /// How long to wait before starting the animation.
  final Duration delay;

  /// The spring physics to use. If non-null, [type] is
  /// [NibTransitionType.spring] and [duration]/[curve] are ignored.
  final NibSpringDescription? spring;

  /// Extra delay before the first descendant `NibMotion` that resolves its
  /// `animate` from this widget's propagated variant starts animating.
  final Duration delayChildren;

  /// Extra delay applied per descendant index (in build order) on top of
  /// [delayChildren], for staggering descendants that resolve their `animate`
  /// from this widget's propagated variant.
  final Duration staggerChildren;

  /// A copy with the given fields replaced. Pass [clearSpring] to switch a
  /// spring transition back to curve tweening.
  NibTransition copyWith({
    Duration? duration,
    Curve? curve,
    Duration? delay,
    NibSpringDescription? spring,
    bool clearSpring = false,
    Duration? staggerChildren,
    Duration? delayChildren,
  }) {
    return NibTransition(
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      delay: delay ?? this.delay,
      spring: clearSpring ? null : (spring ?? this.spring),
      staggerChildren: staggerChildren ?? this.staggerChildren,
      delayChildren: delayChildren ?? this.delayChildren,
    );
  }

  /// Throws an [ArgumentError] if any duration or delay is negative.
  ///
  /// `const` constructors cannot assert on a [Duration], so animation entry
  /// points call this (in debug builds) and clamp in release builds.
  void validate() {
    void check(String name, Duration value) {
      if (value.isNegative) {
        throw ArgumentError.value(value, name, 'must not be negative');
      }
    }

    check('duration', duration);
    check('delay', delay);
    check('delayChildren', delayChildren);
    check('staggerChildren', staggerChildren);
  }

  /// A copy with negative durations and delays replaced by [Duration.zero].
  ///
  /// Used by release builds, where [validate] is skipped, so a bad value
  /// degrades to "instant" instead of reaching `AnimationController`.
  NibTransition sanitized() {
    Duration clamp(Duration d) => d.isNegative ? Duration.zero : d;
    if (!duration.isNegative &&
        !delay.isNegative &&
        !delayChildren.isNegative &&
        !staggerChildren.isNegative) {
      return this;
    }
    return NibTransition(
      duration: clamp(duration),
      curve: curve,
      delay: clamp(delay),
      spring: spring,
      staggerChildren: clamp(staggerChildren),
      delayChildren: clamp(delayChildren),
    );
  }

  /// Whether this transition is driven by [spring] physics or by
  /// [duration]/[curve] tweening.
  NibTransitionType get type =>
      spring != null ? NibTransitionType.spring : NibTransitionType.tween;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NibTransition &&
        other.duration == duration &&
        other.curve == curve &&
        other.delay == delay &&
        other.spring == spring &&
        other.delayChildren == delayChildren &&
        other.staggerChildren == staggerChildren;
  }

  @override
  int get hashCode => Object.hash(
    duration,
    curve,
    delay,
    spring,
    delayChildren,
    staggerChildren,
  );
}
