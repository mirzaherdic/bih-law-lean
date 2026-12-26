import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BdZospi27

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bd-zospi-27.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o slobodi pristupa informacijama čl. 24 st. 9, 26 st. 3 and 27 st. 3: the form in which an institution turns down a request.

* act: Zakon o slobodi pristupa informacijama u Brčko distriktu Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 38/25; jurisdiction `brcko`, rank `law`;
  version: 38/25 (never amended).
* situation: A request for access to information before an institution of the District, by whether the institution holds the information and can find who does, whether it stayed unclear after a call to correct it, and whether one of five grounds of refusal of čl. 27 st. 3 is met.
* measures: .
* feature `notHeld` (yes/no): institucija ne posjeduje informaciju i ne može utvrditi vlasnika (čl. 24 st. 9: "ne posjeduje informaciju i ne može utvrditi koja institucija Distrikta je vlasnik informacije").
* feature `unclear` (yes/no): zahtjev nije ispravljen i ne može se utvrditi o kojoj je informaciji riječ (čl. 26 st. 3: "se ne može sa sigurnošću utvrditi o kojoj traženoj informaciji je riječ").
* feature `sameWithin90` (yes/no): je podnosilac zahtjeva informaciju već dobio, a nije protekao rok od 90 dana (čl. 27 st. 3 tač. a: "je podnosilac zahtjeva informaciju već dobio, a nije protekao rok od 90 dana računajući od dana podnošenja prethodnog zahtjeva").
* feature `published` (yes/no): informacija je javno objavljena (čl. 27 st. 3 tač. b: "je informacija javno objavljena").
* feature `notRequest` (yes/no): podnesak se ne smatra zahtjevom u smislu člana 24 stava 6 (čl. 27 st. 3 tač. e: "se podnesak ne smatra zahtjevom u smislu člana 24 stava 6 ovog zakona").
* feature `notInformation` (yes/no): traži se informacija koja se ne smatra informacijom u smislu člana 2 (čl. 27 st. 3 tač. h: "se traži informacija koja se ne smatra informacijom u smislu člana 2 stava 1 tačke c) ovog zakona").
* feature `abuse` (yes/no): očito zloupotrebljava pravo na pristup informaciji (čl. 27 st. 3 tač. i: "jedan ili više međusobno povezanih podnosilaca putem jednog ili više funkcionalno povezanih zahtjeva očito zloupotrebljava pravo na pristup informaciji").
* the search runs once per feature assignment (128, `assignments`), each a threshold grid.
* no gap search: the grounds listed are not the whole law: a request that is met, and the grounds of čl. 27 st. 3 c, d, f and g, are left out; the gap was read by hand (documentation/leads/mh-2361-gender-equality-and-access-laws.md).
* reading: One request is turned down in one form: a conclusion (zaključak) that rejects is not a decision (rješenje) that refuses (Outcomes.exact).
* reading: The act says nowhere which ground comes first when a request meets two of them, so every pair of facts is admitted; whether two facts can really meet is read by hand for each raw collision (documentation/leads/mh-2361-gender-equality-and-access-laws.md).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BdZospi27

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o slobodi pristupa informacijama u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 38/25). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o slobodi pristupa informacijama u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 38/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- institucija ne posjeduje informaciju i ne može utvrditi vlasnika (čl. 24 st. 9: "ne posjeduje informaciju i ne može utvrditi koja institucija Distrikta je vlasnik informacije") -/
  notHeld : Bool
  /-- zahtjev nije ispravljen i ne može se utvrditi o kojoj je informaciji riječ (čl. 26 st. 3: "se ne može sa sigurnošću utvrditi o kojoj traženoj informaciji je riječ") -/
  unclear : Bool
  /-- je podnosilac zahtjeva informaciju već dobio, a nije protekao rok od 90 dana (čl. 27 st. 3 tač. a: "je podnosilac zahtjeva informaciju već dobio, a nije protekao rok od 90 dana računajući od dana podnošenja prethodnog zahtjeva") -/
  sameWithin90 : Bool
  /-- informacija je javno objavljena (čl. 27 st. 3 tač. b: "je informacija javno objavljena") -/
  published : Bool
  /-- podnesak se ne smatra zahtjevom u smislu člana 24 stava 6 (čl. 27 st. 3 tač. e: "se podnesak ne smatra zahtjevom u smislu člana 24 stava 6 ovog zakona") -/
  notRequest : Bool
  /-- traži se informacija koja se ne smatra informacijom u smislu člana 2 (čl. 27 st. 3 tač. h: "se traži informacija koja se ne smatra informacijom u smislu člana 2 stava 1 tačke c) ovog zakona") -/
  notInformation : Bool
  /-- očito zloupotrebljava pravo na pristup informaciji (čl. 27 st. 3 tač. i: "jedan ili više međusobno povezanih podnosilaca putem jednog ili više funkcionalno povezanih zahtjeva očito zloupotrebljava pravo na pristup informaciji") -/
  abuse : Bool
  deriving DecidableEq, Repr

/-- notHeld = false, unclear = false, sameWithin90 = false, published = false, notRequest = false, notInformation = false, abuse = false -/
def a0 : Features := ⟨false, false, false, false, false, false, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = false, notRequest = false, notInformation = false, abuse = true -/
def a1 : Features := ⟨false, false, false, false, false, false, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = false, notRequest = false, notInformation = true, abuse = false -/
def a2 : Features := ⟨false, false, false, false, false, true, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = false, notRequest = false, notInformation = true, abuse = true -/
def a3 : Features := ⟨false, false, false, false, false, true, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = false, notRequest = true, notInformation = false, abuse = false -/
def a4 : Features := ⟨false, false, false, false, true, false, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = false, notRequest = true, notInformation = false, abuse = true -/
def a5 : Features := ⟨false, false, false, false, true, false, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = false, notRequest = true, notInformation = true, abuse = false -/
def a6 : Features := ⟨false, false, false, false, true, true, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = false, notRequest = true, notInformation = true, abuse = true -/
def a7 : Features := ⟨false, false, false, false, true, true, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = true, notRequest = false, notInformation = false, abuse = false -/
def a8 : Features := ⟨false, false, false, true, false, false, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = true, notRequest = false, notInformation = false, abuse = true -/
def a9 : Features := ⟨false, false, false, true, false, false, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = true, notRequest = false, notInformation = true, abuse = false -/
def a10 : Features := ⟨false, false, false, true, false, true, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = true, notRequest = false, notInformation = true, abuse = true -/
def a11 : Features := ⟨false, false, false, true, false, true, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = true, notRequest = true, notInformation = false, abuse = false -/
def a12 : Features := ⟨false, false, false, true, true, false, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = true, notRequest = true, notInformation = false, abuse = true -/
def a13 : Features := ⟨false, false, false, true, true, false, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = true, notRequest = true, notInformation = true, abuse = false -/
def a14 : Features := ⟨false, false, false, true, true, true, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = false, published = true, notRequest = true, notInformation = true, abuse = true -/
def a15 : Features := ⟨false, false, false, true, true, true, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = false, notRequest = false, notInformation = false, abuse = false -/
def a16 : Features := ⟨false, false, true, false, false, false, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = false, notRequest = false, notInformation = false, abuse = true -/
def a17 : Features := ⟨false, false, true, false, false, false, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = false, notRequest = false, notInformation = true, abuse = false -/
def a18 : Features := ⟨false, false, true, false, false, true, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = false, notRequest = false, notInformation = true, abuse = true -/
def a19 : Features := ⟨false, false, true, false, false, true, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = false, notRequest = true, notInformation = false, abuse = false -/
def a20 : Features := ⟨false, false, true, false, true, false, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = false, notRequest = true, notInformation = false, abuse = true -/
def a21 : Features := ⟨false, false, true, false, true, false, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = false, notRequest = true, notInformation = true, abuse = false -/
def a22 : Features := ⟨false, false, true, false, true, true, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = false, notRequest = true, notInformation = true, abuse = true -/
def a23 : Features := ⟨false, false, true, false, true, true, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = true, notRequest = false, notInformation = false, abuse = false -/
def a24 : Features := ⟨false, false, true, true, false, false, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = true, notRequest = false, notInformation = false, abuse = true -/
def a25 : Features := ⟨false, false, true, true, false, false, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = true, notRequest = false, notInformation = true, abuse = false -/
def a26 : Features := ⟨false, false, true, true, false, true, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = true, notRequest = false, notInformation = true, abuse = true -/
def a27 : Features := ⟨false, false, true, true, false, true, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = true, notRequest = true, notInformation = false, abuse = false -/
def a28 : Features := ⟨false, false, true, true, true, false, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = true, notRequest = true, notInformation = false, abuse = true -/
def a29 : Features := ⟨false, false, true, true, true, false, true⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = true, notRequest = true, notInformation = true, abuse = false -/
def a30 : Features := ⟨false, false, true, true, true, true, false⟩
/-- notHeld = false, unclear = false, sameWithin90 = true, published = true, notRequest = true, notInformation = true, abuse = true -/
def a31 : Features := ⟨false, false, true, true, true, true, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = false, notRequest = false, notInformation = false, abuse = false -/
def a32 : Features := ⟨false, true, false, false, false, false, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = false, notRequest = false, notInformation = false, abuse = true -/
def a33 : Features := ⟨false, true, false, false, false, false, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = false, notRequest = false, notInformation = true, abuse = false -/
def a34 : Features := ⟨false, true, false, false, false, true, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = false, notRequest = false, notInformation = true, abuse = true -/
def a35 : Features := ⟨false, true, false, false, false, true, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = false, notRequest = true, notInformation = false, abuse = false -/
def a36 : Features := ⟨false, true, false, false, true, false, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = false, notRequest = true, notInformation = false, abuse = true -/
def a37 : Features := ⟨false, true, false, false, true, false, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = false, notRequest = true, notInformation = true, abuse = false -/
def a38 : Features := ⟨false, true, false, false, true, true, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = false, notRequest = true, notInformation = true, abuse = true -/
def a39 : Features := ⟨false, true, false, false, true, true, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = true, notRequest = false, notInformation = false, abuse = false -/
def a40 : Features := ⟨false, true, false, true, false, false, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = true, notRequest = false, notInformation = false, abuse = true -/
def a41 : Features := ⟨false, true, false, true, false, false, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = true, notRequest = false, notInformation = true, abuse = false -/
def a42 : Features := ⟨false, true, false, true, false, true, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = true, notRequest = false, notInformation = true, abuse = true -/
def a43 : Features := ⟨false, true, false, true, false, true, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = true, notRequest = true, notInformation = false, abuse = false -/
def a44 : Features := ⟨false, true, false, true, true, false, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = true, notRequest = true, notInformation = false, abuse = true -/
def a45 : Features := ⟨false, true, false, true, true, false, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = true, notRequest = true, notInformation = true, abuse = false -/
def a46 : Features := ⟨false, true, false, true, true, true, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = false, published = true, notRequest = true, notInformation = true, abuse = true -/
def a47 : Features := ⟨false, true, false, true, true, true, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = false, notRequest = false, notInformation = false, abuse = false -/
def a48 : Features := ⟨false, true, true, false, false, false, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = false, notRequest = false, notInformation = false, abuse = true -/
def a49 : Features := ⟨false, true, true, false, false, false, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = false, notRequest = false, notInformation = true, abuse = false -/
def a50 : Features := ⟨false, true, true, false, false, true, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = false, notRequest = false, notInformation = true, abuse = true -/
def a51 : Features := ⟨false, true, true, false, false, true, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = false, notRequest = true, notInformation = false, abuse = false -/
def a52 : Features := ⟨false, true, true, false, true, false, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = false, notRequest = true, notInformation = false, abuse = true -/
def a53 : Features := ⟨false, true, true, false, true, false, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = false, notRequest = true, notInformation = true, abuse = false -/
def a54 : Features := ⟨false, true, true, false, true, true, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = false, notRequest = true, notInformation = true, abuse = true -/
def a55 : Features := ⟨false, true, true, false, true, true, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = true, notRequest = false, notInformation = false, abuse = false -/
def a56 : Features := ⟨false, true, true, true, false, false, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = true, notRequest = false, notInformation = false, abuse = true -/
def a57 : Features := ⟨false, true, true, true, false, false, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = true, notRequest = false, notInformation = true, abuse = false -/
def a58 : Features := ⟨false, true, true, true, false, true, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = true, notRequest = false, notInformation = true, abuse = true -/
def a59 : Features := ⟨false, true, true, true, false, true, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = true, notRequest = true, notInformation = false, abuse = false -/
def a60 : Features := ⟨false, true, true, true, true, false, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = true, notRequest = true, notInformation = false, abuse = true -/
def a61 : Features := ⟨false, true, true, true, true, false, true⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = true, notRequest = true, notInformation = true, abuse = false -/
def a62 : Features := ⟨false, true, true, true, true, true, false⟩
/-- notHeld = false, unclear = true, sameWithin90 = true, published = true, notRequest = true, notInformation = true, abuse = true -/
def a63 : Features := ⟨false, true, true, true, true, true, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = false, notRequest = false, notInformation = false, abuse = false -/
def a64 : Features := ⟨true, false, false, false, false, false, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = false, notRequest = false, notInformation = false, abuse = true -/
def a65 : Features := ⟨true, false, false, false, false, false, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = false, notRequest = false, notInformation = true, abuse = false -/
def a66 : Features := ⟨true, false, false, false, false, true, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = false, notRequest = false, notInformation = true, abuse = true -/
def a67 : Features := ⟨true, false, false, false, false, true, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = false, notRequest = true, notInformation = false, abuse = false -/
def a68 : Features := ⟨true, false, false, false, true, false, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = false, notRequest = true, notInformation = false, abuse = true -/
def a69 : Features := ⟨true, false, false, false, true, false, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = false, notRequest = true, notInformation = true, abuse = false -/
def a70 : Features := ⟨true, false, false, false, true, true, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = false, notRequest = true, notInformation = true, abuse = true -/
def a71 : Features := ⟨true, false, false, false, true, true, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = true, notRequest = false, notInformation = false, abuse = false -/
def a72 : Features := ⟨true, false, false, true, false, false, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = true, notRequest = false, notInformation = false, abuse = true -/
def a73 : Features := ⟨true, false, false, true, false, false, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = true, notRequest = false, notInformation = true, abuse = false -/
def a74 : Features := ⟨true, false, false, true, false, true, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = true, notRequest = false, notInformation = true, abuse = true -/
def a75 : Features := ⟨true, false, false, true, false, true, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = true, notRequest = true, notInformation = false, abuse = false -/
def a76 : Features := ⟨true, false, false, true, true, false, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = true, notRequest = true, notInformation = false, abuse = true -/
def a77 : Features := ⟨true, false, false, true, true, false, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = true, notRequest = true, notInformation = true, abuse = false -/
def a78 : Features := ⟨true, false, false, true, true, true, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = false, published = true, notRequest = true, notInformation = true, abuse = true -/
def a79 : Features := ⟨true, false, false, true, true, true, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = false, notRequest = false, notInformation = false, abuse = false -/
def a80 : Features := ⟨true, false, true, false, false, false, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = false, notRequest = false, notInformation = false, abuse = true -/
def a81 : Features := ⟨true, false, true, false, false, false, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = false, notRequest = false, notInformation = true, abuse = false -/
def a82 : Features := ⟨true, false, true, false, false, true, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = false, notRequest = false, notInformation = true, abuse = true -/
def a83 : Features := ⟨true, false, true, false, false, true, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = false, notRequest = true, notInformation = false, abuse = false -/
def a84 : Features := ⟨true, false, true, false, true, false, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = false, notRequest = true, notInformation = false, abuse = true -/
def a85 : Features := ⟨true, false, true, false, true, false, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = false, notRequest = true, notInformation = true, abuse = false -/
def a86 : Features := ⟨true, false, true, false, true, true, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = false, notRequest = true, notInformation = true, abuse = true -/
def a87 : Features := ⟨true, false, true, false, true, true, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = true, notRequest = false, notInformation = false, abuse = false -/
def a88 : Features := ⟨true, false, true, true, false, false, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = true, notRequest = false, notInformation = false, abuse = true -/
def a89 : Features := ⟨true, false, true, true, false, false, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = true, notRequest = false, notInformation = true, abuse = false -/
def a90 : Features := ⟨true, false, true, true, false, true, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = true, notRequest = false, notInformation = true, abuse = true -/
def a91 : Features := ⟨true, false, true, true, false, true, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = true, notRequest = true, notInformation = false, abuse = false -/
def a92 : Features := ⟨true, false, true, true, true, false, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = true, notRequest = true, notInformation = false, abuse = true -/
def a93 : Features := ⟨true, false, true, true, true, false, true⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = true, notRequest = true, notInformation = true, abuse = false -/
def a94 : Features := ⟨true, false, true, true, true, true, false⟩
/-- notHeld = true, unclear = false, sameWithin90 = true, published = true, notRequest = true, notInformation = true, abuse = true -/
def a95 : Features := ⟨true, false, true, true, true, true, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = false, notRequest = false, notInformation = false, abuse = false -/
def a96 : Features := ⟨true, true, false, false, false, false, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = false, notRequest = false, notInformation = false, abuse = true -/
def a97 : Features := ⟨true, true, false, false, false, false, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = false, notRequest = false, notInformation = true, abuse = false -/
def a98 : Features := ⟨true, true, false, false, false, true, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = false, notRequest = false, notInformation = true, abuse = true -/
def a99 : Features := ⟨true, true, false, false, false, true, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = false, notRequest = true, notInformation = false, abuse = false -/
def a100 : Features := ⟨true, true, false, false, true, false, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = false, notRequest = true, notInformation = false, abuse = true -/
def a101 : Features := ⟨true, true, false, false, true, false, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = false, notRequest = true, notInformation = true, abuse = false -/
def a102 : Features := ⟨true, true, false, false, true, true, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = false, notRequest = true, notInformation = true, abuse = true -/
def a103 : Features := ⟨true, true, false, false, true, true, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = true, notRequest = false, notInformation = false, abuse = false -/
def a104 : Features := ⟨true, true, false, true, false, false, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = true, notRequest = false, notInformation = false, abuse = true -/
def a105 : Features := ⟨true, true, false, true, false, false, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = true, notRequest = false, notInformation = true, abuse = false -/
def a106 : Features := ⟨true, true, false, true, false, true, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = true, notRequest = false, notInformation = true, abuse = true -/
def a107 : Features := ⟨true, true, false, true, false, true, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = true, notRequest = true, notInformation = false, abuse = false -/
def a108 : Features := ⟨true, true, false, true, true, false, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = true, notRequest = true, notInformation = false, abuse = true -/
def a109 : Features := ⟨true, true, false, true, true, false, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = true, notRequest = true, notInformation = true, abuse = false -/
def a110 : Features := ⟨true, true, false, true, true, true, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = false, published = true, notRequest = true, notInformation = true, abuse = true -/
def a111 : Features := ⟨true, true, false, true, true, true, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = false, notRequest = false, notInformation = false, abuse = false -/
def a112 : Features := ⟨true, true, true, false, false, false, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = false, notRequest = false, notInformation = false, abuse = true -/
def a113 : Features := ⟨true, true, true, false, false, false, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = false, notRequest = false, notInformation = true, abuse = false -/
def a114 : Features := ⟨true, true, true, false, false, true, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = false, notRequest = false, notInformation = true, abuse = true -/
def a115 : Features := ⟨true, true, true, false, false, true, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = false, notRequest = true, notInformation = false, abuse = false -/
def a116 : Features := ⟨true, true, true, false, true, false, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = false, notRequest = true, notInformation = false, abuse = true -/
def a117 : Features := ⟨true, true, true, false, true, false, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = false, notRequest = true, notInformation = true, abuse = false -/
def a118 : Features := ⟨true, true, true, false, true, true, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = false, notRequest = true, notInformation = true, abuse = true -/
def a119 : Features := ⟨true, true, true, false, true, true, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = true, notRequest = false, notInformation = false, abuse = false -/
def a120 : Features := ⟨true, true, true, true, false, false, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = true, notRequest = false, notInformation = false, abuse = true -/
def a121 : Features := ⟨true, true, true, true, false, false, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = true, notRequest = false, notInformation = true, abuse = false -/
def a122 : Features := ⟨true, true, true, true, false, true, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = true, notRequest = false, notInformation = true, abuse = true -/
def a123 : Features := ⟨true, true, true, true, false, true, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = true, notRequest = true, notInformation = false, abuse = false -/
def a124 : Features := ⟨true, true, true, true, true, false, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = true, notRequest = true, notInformation = false, abuse = true -/
def a125 : Features := ⟨true, true, true, true, true, false, true⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = true, notRequest = true, notInformation = true, abuse = false -/
def a126 : Features := ⟨true, true, true, true, true, true, false⟩
/-- notHeld = true, unclear = true, sameWithin90 = true, published = true, notRequest = true, notInformation = true, abuse = true -/
def a127 : Features := ⟨true, true, true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39, a40, a41, a42, a43, a44, a45, a46, a47, a48, a49, a50, a51, a52, a53, a54, a55, a56, a57, a58, a59, a60, a61, a62, a63, a64, a65, a66, a67, a68, a69, a70, a71, a72, a73, a74, a75, a76, a77, a78, a79, a80, a81, a82, a83, a84, a85, a86, a87, a88, a89, a90, a91, a92, a93, a94, a95, a96, a97, a98, a99, a100, a101, a102, a103, a104, a105, a106, a107, a108, a109, a110, a111, a112, a113, a114, a115, a116, a117, a118, a119, a120, a121, a122, a123, a124, a125, a126, a127], fun f => by cases f with | mk x0 x1 x2 x3 x4 x5 x6 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> cases x5 <;> cases x6 <;> decide⟩

/-- the form in which the request is turned down. -/
inductive Outcome where
  /-- zaklju -/
  | conclusion
  /-- rješenjem -/
  | decision
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 24 st. 9, its own conditions: "Ako institucija Distrikta ne posjeduje informaciju i ne može utvrditi koja institucija Distrikta je vlasnik informacije u roku od osam dana donosi zaključak kojim odbacuje zahtjev zbog nenadležnosti" -/
def c24_9 : FRule Features Outcome :=
  ⟨"čl. 24 st. 9", [⟨fun f => decide (f.notHeld = true), .always⟩], Outcome.conclusion⟩
def g24_9 : FRule Features Outcome := c24_9
/-- čl. 26 st. 3, its own conditions: "Ako podnosilac zahtjeva ne ispravi zahtjev na odgovarajući način, a na osnovu dostavljenog se ne može sa sigurnošću utvrditi o kojoj traženoj informaciji je riječ, institucija Distrikta zaključkom odbacuje zahtjev kao neuredan" -/
def c26_3 : FRule Features Outcome :=
  ⟨"čl. 26 st. 3", [⟨fun f => decide (f.unclear = true), .always⟩], Outcome.conclusion⟩
def g26_3 : FRule Features Outcome := c26_3
/-- čl. 27 st. 3 tač. a, its own conditions: "je podnosilac zahtjeva informaciju već dobio, a nije protekao rok od 90 dana računajući od dana podnošenja prethodnog zahtjeva" -/
def c27_3_a : FRule Features Outcome :=
  ⟨"čl. 27 st. 3 tač. a", [⟨fun f => decide (f.sameWithin90 = true), .always⟩], Outcome.decision⟩
def g27_3_a : FRule Features Outcome := c27_3_a
/-- čl. 27 st. 3 tač. b, its own conditions: "je informacija javno objavljena" -/
def c27_3_b : FRule Features Outcome :=
  ⟨"čl. 27 st. 3 tač. b", [⟨fun f => decide (f.published = true), .always⟩], Outcome.decision⟩
def g27_3_b : FRule Features Outcome := c27_3_b
/-- čl. 27 st. 3 tač. e, its own conditions: "se podnesak ne smatra zahtjevom u smislu člana 24 stava 6 ovog zakona" -/
def c27_3_e : FRule Features Outcome :=
  ⟨"čl. 27 st. 3 tač. e", [⟨fun f => decide (f.notRequest = true), .always⟩], Outcome.decision⟩
def g27_3_e : FRule Features Outcome := c27_3_e
/-- čl. 27 st. 3 tač. h, its own conditions: "se traži informacija koja se ne smatra informacijom u smislu člana 2 stava 1 tačke c) ovog zakona" -/
def c27_3_h : FRule Features Outcome :=
  ⟨"čl. 27 st. 3 tač. h", [⟨fun f => decide (f.notInformation = true), .always⟩], Outcome.decision⟩
def g27_3_h : FRule Features Outcome := c27_3_h
/-- čl. 27 st. 3 tač. i, its own conditions: "jedan ili više međusobno povezanih podnosilaca putem jednog ili više funkcionalno povezanih zahtjeva očito zloupotrebljava pravo na pristup informaciji" -/
def c27_3_i : FRule Features Outcome :=
  ⟨"čl. 27 st. 3 tač. i", [⟨fun f => decide (f.abuse = true), .always⟩], Outcome.decision⟩
def g27_3_i : FRule Features Outcome := c27_3_i

def rules : List (FRule Features Outcome) :=
  [g24_9, g26_3, g27_3_a, g27_3_b, g27_3_e, g27_3_h, g27_3_i]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: no two rules give different outcomes for any value. -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) = .none := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: no two rules give different outcomes for any value. -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) = .none := by decide

/-- Text, a26: no two rules give different outcomes for any value. -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) = .none := by decide

/-- Text, a27: no two rules give different outcomes for any value. -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) = .none := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: no two rules give different outcomes for any value. -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) = .none := by decide

/-- Text, a30: no two rules give different outcomes for any value. -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) = .none := by decide

/-- Text, a31: no two rules give different outcomes for any value. -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) = .none := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a34: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a36: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3")] := by decide

/-- Text, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a38: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a39: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a40: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_40 : checkOverlaps (Text.schedule.at a40) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3")] := by decide

/-- Text, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_41 : checkOverlaps (Text.schedule.at a41) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a42: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_42 : checkOverlaps (Text.schedule.at a42) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a43: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_43 : checkOverlaps (Text.schedule.at a43) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a44: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_44 : checkOverlaps (Text.schedule.at a44) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3")] := by decide

/-- Text, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_45 : checkOverlaps (Text.schedule.at a45) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a46: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_46 : checkOverlaps (Text.schedule.at a46) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_47 : checkOverlaps (Text.schedule.at a47) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a48: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_48 : checkOverlaps (Text.schedule.at a48) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3")] := by decide

/-- Text, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_49 : checkOverlaps (Text.schedule.at a49) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a50: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_50 : checkOverlaps (Text.schedule.at a50) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_51 : checkOverlaps (Text.schedule.at a51) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a52: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_52 : checkOverlaps (Text.schedule.at a52) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3")] := by decide

/-- Text, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_53 : checkOverlaps (Text.schedule.at a53) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a54: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_54 : checkOverlaps (Text.schedule.at a54) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_55 : checkOverlaps (Text.schedule.at a55) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a56: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_56 : checkOverlaps (Text.schedule.at a56) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3")] := by decide

/-- Text, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_57 : checkOverlaps (Text.schedule.at a57) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a58: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_58 : checkOverlaps (Text.schedule.at a58) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_59 : checkOverlaps (Text.schedule.at a59) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a60: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_60 : checkOverlaps (Text.schedule.at a60) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3")] := by decide

/-- Text, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_61 : checkOverlaps (Text.schedule.at a61) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a62: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_62 : checkOverlaps (Text.schedule.at a62) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_63 : checkOverlaps (Text.schedule.at a63) =
    .found [([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a64: no two rules give different outcomes for any value. -/
theorem text_overlaps_64 : checkOverlaps (Text.schedule.at a64) = .none := by decide

/-- Text, a65: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_65 : checkOverlaps (Text.schedule.at a65) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a66: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_66 : checkOverlaps (Text.schedule.at a66) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9")] := by decide

/-- Text, a67: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_67 : checkOverlaps (Text.schedule.at a67) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a68: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_68 : checkOverlaps (Text.schedule.at a68) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9")] := by decide

/-- Text, a69: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_69 : checkOverlaps (Text.schedule.at a69) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a70: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_70 : checkOverlaps (Text.schedule.at a70) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9")] := by decide

/-- Text, a71: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_71 : checkOverlaps (Text.schedule.at a71) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a72: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_72 : checkOverlaps (Text.schedule.at a72) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9")] := by decide

/-- Text, a73: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_73 : checkOverlaps (Text.schedule.at a73) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a74: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_74 : checkOverlaps (Text.schedule.at a74) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9")] := by decide

/-- Text, a75: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_75 : checkOverlaps (Text.schedule.at a75) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a76: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_76 : checkOverlaps (Text.schedule.at a76) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9")] := by decide

/-- Text, a77: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_77 : checkOverlaps (Text.schedule.at a77) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a78: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_78 : checkOverlaps (Text.schedule.at a78) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9")] := by decide

/-- Text, a79: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_79 : checkOverlaps (Text.schedule.at a79) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a80: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_80 : checkOverlaps (Text.schedule.at a80) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9")] := by decide

/-- Text, a81: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_81 : checkOverlaps (Text.schedule.at a81) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a82: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_82 : checkOverlaps (Text.schedule.at a82) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9")] := by decide

/-- Text, a83: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_83 : checkOverlaps (Text.schedule.at a83) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a84: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_84 : checkOverlaps (Text.schedule.at a84) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9")] := by decide

/-- Text, a85: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_85 : checkOverlaps (Text.schedule.at a85) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a86: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_86 : checkOverlaps (Text.schedule.at a86) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9")] := by decide

/-- Text, a87: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_87 : checkOverlaps (Text.schedule.at a87) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a88: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_88 : checkOverlaps (Text.schedule.at a88) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9")] := by decide

/-- Text, a89: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_89 : checkOverlaps (Text.schedule.at a89) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a90: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_90 : checkOverlaps (Text.schedule.at a90) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9")] := by decide

/-- Text, a91: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_91 : checkOverlaps (Text.schedule.at a91) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a92: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_92 : checkOverlaps (Text.schedule.at a92) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9")] := by decide

/-- Text, a93: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_93 : checkOverlaps (Text.schedule.at a93) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a94: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_94 : checkOverlaps (Text.schedule.at a94) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9")] := by decide

/-- Text, a95: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_95 : checkOverlaps (Text.schedule.at a95) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9")] := by decide

/-- Text, a96: no two rules give different outcomes for any value. -/
theorem text_overlaps_96 : checkOverlaps (Text.schedule.at a96) = .none := by decide

/-- Text, a97: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_97 : checkOverlaps (Text.schedule.at a97) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a98: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_98 : checkOverlaps (Text.schedule.at a98) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a99: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_99 : checkOverlaps (Text.schedule.at a99) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a100: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_100 : checkOverlaps (Text.schedule.at a100) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3")] := by decide

/-- Text, a101: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_101 : checkOverlaps (Text.schedule.at a101) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a102: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_102 : checkOverlaps (Text.schedule.at a102) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a103: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_103 : checkOverlaps (Text.schedule.at a103) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a104: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_104 : checkOverlaps (Text.schedule.at a104) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3")] := by decide

/-- Text, a105: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_105 : checkOverlaps (Text.schedule.at a105) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a106: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_106 : checkOverlaps (Text.schedule.at a106) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a107: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_107 : checkOverlaps (Text.schedule.at a107) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a108: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_108 : checkOverlaps (Text.schedule.at a108) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3")] := by decide

/-- Text, a109: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_109 : checkOverlaps (Text.schedule.at a109) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a110: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_110 : checkOverlaps (Text.schedule.at a110) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a111: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_111 : checkOverlaps (Text.schedule.at a111) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a112: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_112 : checkOverlaps (Text.schedule.at a112) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3")] := by decide

/-- Text, a113: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_113 : checkOverlaps (Text.schedule.at a113) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a114: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_114 : checkOverlaps (Text.schedule.at a114) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a115: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_115 : checkOverlaps (Text.schedule.at a115) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a116: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_116 : checkOverlaps (Text.schedule.at a116) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3")] := by decide

/-- Text, a117: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_117 : checkOverlaps (Text.schedule.at a117) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a118: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_118 : checkOverlaps (Text.schedule.at a118) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a119: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_119 : checkOverlaps (Text.schedule.at a119) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a120: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_120 : checkOverlaps (Text.schedule.at a120) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3")] := by decide

/-- Text, a121: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_121 : checkOverlaps (Text.schedule.at a121) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a122: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_122 : checkOverlaps (Text.schedule.at a122) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a123: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_123 : checkOverlaps (Text.schedule.at a123) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a124: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_124 : checkOverlaps (Text.schedule.at a124) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3")] := by decide

/-- Text, a125: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_125 : checkOverlaps (Text.schedule.at a125) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

/-- Text, a126: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_126 : checkOverlaps (Text.schedule.at a126) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3")] := by decide

/-- Text, a127: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_127 : checkOverlaps (Text.schedule.at a127) =
    .found [([], "čl. 24 st. 9", "čl. 27 st. 3 tač. a"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. b"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. e"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. h"),
      ([], "čl. 24 st. 9", "čl. 27 st. 3 tač. i"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. a"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. b"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. e"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. h"),
      ([], "čl. 26 st. 3", "čl. 27 st. 3 tač. i"),
      ([], "čl. 27 st. 3 tač. a", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. a", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. b", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. b", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. e", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. e", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. h", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. h", "čl. 26 st. 3"),
      ([], "čl. 27 st. 3 tač. i", "čl. 24 st. 9"),
      ([], "čl. 27 st. 3 tač. i", "čl. 26 st. 3")] := by decide

theorem text_reach_c24_9 : Text.g24_9.Holds a64 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g24_9.cond a64) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_3 : Text.g26_3.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_3.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_3_a : Text.g27_3_a.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_3_a.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_3_b : Text.g27_3_b.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_3_b.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_3_e : Text.g27_3_e.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_3_e.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_3_h : Text.g27_3_h.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_3_h.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_3_i : Text.g27_3_i.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_3_i.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A request for access to information before an institution of the District, by whether the institution holds the information and can find who does, whether it stayed unclear after a call to correct it, and whether one of five grounds of refusal of čl. 27 st. 3 is met. -/
structure Request where
  /-- institucija ne posjeduje informaciju i ne može utvrditi vlasnika -/
  notHeld : Bool
  /-- zahtjev nije ispravljen i ne može se utvrditi o kojoj je informaciji riječ -/
  unclear : Bool
  /-- je podnosilac zahtjeva informaciju već dobio, a nije protekao rok od 90 dana -/
  sameWithin90 : Bool
  /-- informacija je javno objavljena -/
  published : Bool
  /-- podnesak se ne smatra zahtjevom u smislu člana 24 stava 6 -/
  notRequest : Bool
  /-- traži se informacija koja se ne smatra informacijom u smislu člana 2 -/
  notInformation : Bool
  /-- očito zloupotrebljava pravo na pristup informaciji -/
  abuse : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Request`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Request where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Request`. -/
def feat (s : Request) : Features := ⟨s.notHeld, s.unclear, s.sameWithin90, s.published, s.notRequest, s.notInformation, s.abuse⟩

/-- čl. 26 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c26_3 : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 3") Text.c26_3 []

/-- čl. 27 st. 3 tač. i, a duty with no exception written elsewhere. -/
abbrev n_c27_3_i : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 3 tač. i") Text.c27_3_i []

/-- čl. 27 st. 3 tač. h, a duty with no exception written elsewhere. -/
abbrev n_c27_3_h : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 3 tač. h") Text.c27_3_h []

/-- čl. 27 st. 3 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c27_3_e : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 3 tač. e") Text.c27_3_e []

/-- čl. 27 st. 3 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c27_3_b : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 3 tač. b") Text.c27_3_b []

/-- čl. 27 st. 3 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c27_3_a : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 3 tač. a") Text.c27_3_a []

/-- čl. 24 st. 9, a duty with no exception written elsewhere. -/
abbrev n_c24_9 : Norm Request Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 24 st. 9") Text.c24_9 []

theorem collide_c26_3_c27_3_i : Collide n_c26_3 n_c27_3_i ⟨false, true, false, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 3 only, one under čl. 27 st. 3 tač. i only): no
priority rule settles the collision. -/
theorem genuine_c26_3_c27_3_i : GenuineConflictAt n_c26_3 n_c27_3_i ⟨false, true, false, false, false, false, true⟩ :=
  ⟨collide_c26_3_c27_3_i, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_3_c27_3_h : Collide n_c26_3 n_c27_3_h ⟨false, true, false, false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 3 only, one under čl. 27 st. 3 tač. h only): no
priority rule settles the collision. -/
theorem genuine_c26_3_c27_3_h : GenuineConflictAt n_c26_3 n_c27_3_h ⟨false, true, false, false, false, true, false⟩ :=
  ⟨collide_c26_3_c27_3_h, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_3_c27_3_e : Collide n_c26_3 n_c27_3_e ⟨false, true, false, false, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 3 only, one under čl. 27 st. 3 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c26_3_c27_3_e : GenuineConflictAt n_c26_3 n_c27_3_e ⟨false, true, false, false, true, false, false⟩ :=
  ⟨collide_c26_3_c27_3_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_3_c27_3_b : Collide n_c26_3 n_c27_3_b ⟨false, true, false, true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 3 only, one under čl. 27 st. 3 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c26_3_c27_3_b : GenuineConflictAt n_c26_3 n_c27_3_b ⟨false, true, false, true, false, false, false⟩ :=
  ⟨collide_c26_3_c27_3_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_3_c27_3_a : Collide n_c26_3 n_c27_3_a ⟨false, true, true, false, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 3 only, one under čl. 27 st. 3 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c26_3_c27_3_a : GenuineConflictAt n_c26_3 n_c27_3_a ⟨false, true, true, false, false, false, false⟩ :=
  ⟨collide_c26_3_c27_3_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c24_9_c27_3_i : Collide n_c24_9 n_c27_3_i ⟨true, false, false, false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 24 st. 9 only, one under čl. 27 st. 3 tač. i only): no
priority rule settles the collision. -/
theorem genuine_c24_9_c27_3_i : GenuineConflictAt n_c24_9 n_c27_3_i ⟨true, false, false, false, false, false, true⟩ :=
  ⟨collide_c24_9_c27_3_i, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c24_9_c27_3_h : Collide n_c24_9 n_c27_3_h ⟨true, false, false, false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 24 st. 9 only, one under čl. 27 st. 3 tač. h only): no
priority rule settles the collision. -/
theorem genuine_c24_9_c27_3_h : GenuineConflictAt n_c24_9 n_c27_3_h ⟨true, false, false, false, false, true, false⟩ :=
  ⟨collide_c24_9_c27_3_h, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c24_9_c27_3_e : Collide n_c24_9 n_c27_3_e ⟨true, false, false, false, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 24 st. 9 only, one under čl. 27 st. 3 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c24_9_c27_3_e : GenuineConflictAt n_c24_9 n_c27_3_e ⟨true, false, false, false, true, false, false⟩ :=
  ⟨collide_c24_9_c27_3_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c24_9_c27_3_b : Collide n_c24_9 n_c27_3_b ⟨true, false, false, true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 24 st. 9 only, one under čl. 27 st. 3 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c24_9_c27_3_b : GenuineConflictAt n_c24_9 n_c27_3_b ⟨true, false, false, true, false, false, false⟩ :=
  ⟨collide_c24_9_c27_3_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c24_9_c27_3_a : Collide n_c24_9 n_c27_3_a ⟨true, false, true, false, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 24 st. 9 only, one under čl. 27 st. 3 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c24_9_c27_3_a : GenuineConflictAt n_c24_9 n_c27_3_a ⟨true, false, true, false, false, false, false⟩ :=
  ⟨collide_c24_9_c27_3_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BdZospi27
