// Tests for RefreshGate: a refresh requested while a read is running must not be lost.
import Foundation

extension DriverTests {
    static func refreshGateTests() {
        print("Actualización pedida durante una lectura")
        var idle = RefreshGate()
        check(idle.request(), "sin lectura en curso → empieza ya")
        check(!idle.finish(), "termina sin pedidos pendientes → no repite")
        check(idle.request(), "después de terminar vuelve a empezar ya")

        var busy = RefreshGate()
        _ = busy.request()
        check(!busy.request(), "pedido durante una lectura → no empieza otra en paralelo")
        check(busy.finish(), "al terminar → repite una vez")
        check(busy.request(), "la repetición empieza")
        check(!busy.finish(), "la repetición termina sin otra más")

        var burst = RefreshGate()
        _ = burst.request()
        _ = burst.request()
        _ = burst.request()
        check(burst.finish(), "dos pedidos durante la lectura → repite")
        _ = burst.request()
        check(!burst.finish(), "…solo una vez")
    }
}
