import SwiftUI

// Command Line Tools omit the SwiftUI State macro. Use its property wrapper.
typealias LocalState<Value> = SwiftUI.State<Value>
