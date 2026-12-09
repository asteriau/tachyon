import QtQuick
import Quickshell
import Quickshell.Services.Polkit

Scope {
    PolkitAgent {
        id: agent
    }

    Prompt {
        flow: agent.isActive ? agent.flow : null
    }
}
