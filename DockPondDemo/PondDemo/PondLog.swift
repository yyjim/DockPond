import LogDock

typealias Log = LogDock.Log<PondLogCategory>

enum PondLogCategory: String, LogCategory {
    case detective = "Detective"
    case party = "Party"
    case studio = "Studio"
}
