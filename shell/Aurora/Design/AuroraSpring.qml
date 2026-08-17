import QtQuick

SpringAnimation {
    id: root

    required property var preset

    spring:   4.0 / (preset.mass * (preset.duration / 1000))
    damping:  preset.damping
    mass:     preset.mass
    epsilon:  0.0005
    velocity: 0
}
