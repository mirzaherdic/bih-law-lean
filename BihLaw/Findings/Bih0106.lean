import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0106: dividends while the combined capital buffer is unmet: forbidden (ZoB čl. 28 st. 1 tač. b, st. 2) vs allowed up to the maximum distributable amount after calculating it and notifying the Agency (Odluka o izračunavanju kapitala banke čl. 45 st. 9, čl. 46 st. 2–4, 8)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the corpus's rebuild, no official
consolidated text; čl. 28 as enacted in 27/17) and the Agency's Odluka o izračunavanju kapitala banke
(Službene novine Federacije BiH 98/23, 13/24; applied from 30. 6. 2024, čl. 150). Formalized in MH-326.

The law: 'Banka ne smije isplaćivati dobit ili dividendu po osnovu običnih dionica, niti obavljati isplate
na osnovu učešća uprave, nadzornog odbora i zaposlenika u dobiti društva u sljedećim slučajevima ako: …
b) banka ne ispunjava stope kapitala i zaštitne slojeve kapitala propisane aktima Agencije' (čl. 28 st. 1);
'Zabrana isplata traje sve dok banka ne otkloni razloge zabrane' (st. 2). The decision: a bank that does
not meet the combined buffer requirement (čl. 45 st. 7) is under the 'ograničenja raspodjele iz člana 46.
st. (2) i (3)' (čl. 45 st. 9; for the conservation buffer also čl. 44 st. 4): it calculates the maximum
distributable amount (NRI) and notifies the Agency (čl. 46 st. 2), makes no distribution before
calculating it (st. 3), every distribution reduces it (st. 4), and when it 'namjerava raspodijeliti neku od
svoje raspoložive dobiti' it notifies the Agency of the amounts, among them the dividend (st. 8 tač. d
podtač. 1). A cash dividend is a distribution relating to CET1 (st. 10 tač. a).

Modelling choices.
* Situation: an FBiH bank that has profit to distribute and to which none of the other grounds of ZoB
  čl. 28 st. 1 (tač. a, c–f) applies (left out of the type, for both norms alike): whether it meets the
  capital ratios (Odluka čl. 38 st. 1 tač. a–c), whether it meets the combined buffer requirement, whether
  it calculated the NRI and notified the Agency, and the NRI in KM.
* Conduct: the cash dividend on ordinary shares the bank pays, in KM.
* 'ne ispunjava stope kapitala i zaštitne slojeve kapitala' is read as failing the ratios or the buffers:
  a bank short of a ratio is always short of the buffer too (the buffer is CET1 above the minimum,
  čl. 44 st. 2), so the reading 'failing both' would leave the buffer words without effect. This is a
  reading of a conjunction, not a term a body determines.
* The decision states no permission in words; it follows from the NRI mechanism, which caps distributions
  at the maximum distributable amount after calculating it and notifying the Agency. That is the
  permission formalized. The law's delegations (čl. 27 st. 6: buffers kept 'na način propisan aktima
  Agencije'; čl. 28 st. 4: variable pay under the Agency's rules; st. 5: 'dodatne uslove zabrane') let the
  Agency set how buffers are kept and add grounds of the ban, not lift it; none is a clause by which
  čl. 28 st. 1 yields to the Agency's acts. Variable pay is left to the Agency (st. 4), so the conduct is
  a dividend.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile. A bylaw
  against its law: genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0106

/-- An FBiH bank with profit to distribute, none of the other grounds of ZoB čl. 28 st. 1 applying. -/
structure Bank where
  /-- Meets the capital ratios (CET1 6,75 %, Tier 1 9 %, own funds 12 %; Odluka čl. 38 st. 1). -/
  meetsRatios : Bool
  /-- Meets the combined buffer requirement (Odluka čl. 45 st. 7). -/
  meetsCombinedBuffer : Bool
  /-- Has calculated the maximum distributable amount (Odluka čl. 46 st. 2–6). -/
  nriCalculated : Bool
  /-- Has notified the Agency (Odluka čl. 46 st. 2, 8). -/
  agencyNotified : Bool
  /-- The maximum distributable amount left, KM (Odluka čl. 46 st. 4). -/
  nri : Nat
  /-- The Agency has prescribed stricter distribution rules for this bank (Odluka čl. 47 st. 4 tač. b; added in
  the cross-check, MH-327). -/
  stricterRules : Bool := false
  deriving Repr

/-- Conduct: the cash dividend on ordinary shares paid, KM. -/
abbrev Dividend := Nat

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o izračunavanju kapitala banke",
    gazette := "Službene novine Federacije BiH 98/23, 13/24", article }

/-- ZoB čl. 28 st. 1 tač. b, st. 2: "Banka ne smije isplaćivati dobit ili dividendu po osnovu običnih
dionica … ako: … b) banka ne ispunjava stope kapitala i zaštitne slojeve kapitala propisane aktima
Agencije," "Zabrana isplata traje sve dok banka ne otkloni razloge zabrane iz stava (1) ovog člana."

Conditions encoded: the bank fails the capital ratios or the buffers. Compliant: no dividend. -/
def noDividend : Norm Bank Dividend :=
  { source := zobSource "čl. 28 st. 1 tač. b, st. 2"
    scope := fun b => b.meetsRatios = false ∨ b.meetsCombinedBuffer = false
    deontic := .duty fun _ d => d = 0 }

/-- Odluka čl. 47 st. 4 tač. b: where the Agency does not approve the capital conservation plan it may
take this measure: "b) propisuje za tu banku stroža pravila za raspodjelu od utvrđenih u članu 46. ove odluke."
Stricter rules replace the distribution permission of čl. 46 for that bank: an exception (added in
the cross-check, MH-327). -/
def stricterRules : Exception Bank :=
  { source := odlukaSource "čl. 47 st. 4 tač. b", holds := fun b => b.stricterRules = true }

/-- Odluka čl. 45 st. 9: "Ako banka ne uspije u potpunosti ispuniti zahtjev iz stava (7) ovog člana,
primjenjuju se ograničenja raspodjele iz člana 46. st. (2) i (3) ove odluke." čl. 46 st. 2: "Banka koje
ne ispunjava zahtjev za kombinovani zaštitni sloj dužna je izračunavati najveći raspodjeljivi iznos
(u daljem tekstu: NRI) i obavijestiti Agenciju." St. 3: "Banka ne smiju prije izračunavanja NRI-a iz
stava (2) ovog člana poduzeti bilo koju od sljedećih aktivnosti: a) izvršiti raspodjelu dobiti vezano uz
redovni osnovni kapital; …" St. 4: "… NRI se umanjuje za sve aktivnosti iz stava (3) tač. a), b) i c)
ovog člana." St. 8: "Ako banka ne ispunjava zahtjev za kombinovani zaštitni sloj, a namjerava
raspodijeliti neku od svoje raspoložive dobiti … o tome obavještava Agenciju i dostavlja sljedeće
informacije: … d) iznos raspoložive dobiti koju namjerava rasporediti na sljedeće: 1) isplatu
dividendi, …"

Conditions encoded: the bank does not meet the combined buffer requirement, has calculated the NRI and
notified the Agency. Allows: a dividend up to the NRI. Exception: stricter rules under čl. 47 st. 4
tač. b (`stricterRules`). -/
def withinNri : Norm Bank Dividend :=
  { source := odlukaSource "čl. 45 st. 9, čl. 46 st. 2–4, 8"
    scope := fun b => b.meetsCombinedBuffer = false ∧ b.nriCalculated = true ∧ b.agencyNotified = true
    exceptions := [stricterRules]
    deontic := .permission fun b d => d ≤ b.nri }

/-- Witness: a bank meets the ratios but not the combined buffer, its leftover CET1 in the third quartile
(factor 0,4), 10 000 000 KM of profit: NRI 4 000 000 KM, calculated and notified. It pays a dividend of
3 000 000 KM. -/
def witness : Bank :=
  { meetsRatios := true, meetsCombinedBuffer := false, nriCalculated := true, agencyNotified := true,
    nri := 4000000 }

theorem collide : Collide withinNri noDividend witness :=
  ⟨⟨⟨rfl, rfl, rfl⟩, fun e he hs => by
      have he' : e = stricterRules := List.mem_singleton.mp he
      subst he'
      exact Bool.false_ne_true hs⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    ⟨3000000, by decide, by decide⟩⟩

/-- The witness in words: an FBiH bank meets its minimum capital ratios but not the combined buffer
requirement on top of them (conservation buffer of 2,5 % plus a systemically important bank buffer); its
CET1 left after the minimum requirements falls in the third quartile of the combined buffer, so the
factor is 0,4, and 10 000 000 KM of profit gives an NRI of 4 000 000 KM, which it calculates and notifies.
The Agency's decision lets it pay a cash dividend of 3 000 000 KM, within the NRI (čl. 45 st. 9, čl. 46
st. 2–4, 8); the law forbids any dividend on ordinary shares while the bank does not meet the buffers
(čl. 28 st. 1 tač. b, st. 2). A bylaw against its law, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict withinNri noDividend :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0106
