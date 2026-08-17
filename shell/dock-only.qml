//@ pragma UseQApplication

import Quickshell
import "modules"

// Mevcut masaüstünün üzerinde sadece dock'u çalıştırır.
// Duvar kağıdı ve üst bar yüklenmez; Plasma'nınkiler yerinde kalır.
ShellRoot {
    Dock {}
}
