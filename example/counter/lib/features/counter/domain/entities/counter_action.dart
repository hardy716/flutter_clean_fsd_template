/// The three mutations the counter accepts.
///
/// An enum rather than the raw strings the transport uses: [name] is already
/// exactly the wire value (`increment` / `decrement` / `reset`), so the wire
/// format costs nothing and an unsupported-action branch becomes unreachable
/// instead of a runtime throw.
enum CounterAction { increment, decrement, reset }
