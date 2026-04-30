@_cdecl("app_main")
func app_main() {
    let wifiMacAddress = MACAddress.read(.wifi)!
    print("WiFi MAC Address: \(wifiMacAddress)\n")

    let a = "scoobly"
    let b = "doobly"
    let c = "woobly"
    let d = "doo"

    while true {
        print(a)
        print(b)
        print(c)
        print(d)
    }
}
