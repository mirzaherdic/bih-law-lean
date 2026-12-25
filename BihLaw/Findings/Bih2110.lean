import BihLaw.Defeasible

/-!
# BIH-2110 (rejected): material costs of the re-use of documents: every state institution, or only exceptionally (state Zakon o slobodi pristupa informacijama čl. 34 st. 3 against čl. 34 st. 4)

Formalized in MH-1556. Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23), čl. 34.

* St. 3: 'Institucija BiH može podnosiocu zahtjeva naplatiti stvarne materijalne troškove ponovne upotrebe dokumenata nastale zbog reprodukcije, davanja na upotrebu i dostavu
  dokumenata, u skladu s kriterijima iz člana 24. stav (4) ovog zakona.'
* St. 4: 'Iznimno, institucija BiH može korisniku naplatiti troškove iz stava (3) ovog člana ako je ispunjen jedan od sljedećih uslova: a) institucija BiH pretežno se finansira iz
  vlastitih prihoda ili b) korisnik zahtijeva informacije kojima institucija BiH osigurava odgovarajuće prihode kojim pokriva troškove njihovog prikupljanja, izrade, reprodukcije i objave.'
* St. 5, 6: 'U slučajevima iz stava (4)' the fee follows criteria of its own and may cover collecting and making the information, 'uključujući razuman povrat'.
* St. 7: the institution publishes the 'kriterijima za naplatu troškova iz člana 24. stav (4)' and the 'kriterijima i načinu obračuna troškova iz stava (4) ovog člana'.

**Both paragraphs allow; neither forbids.** Two permissions never clash (`not_genuine`). The finding needs st. 4 read a contrario, as a ban on charging where neither condition is met. The
article speaks against it: st. 7 names two sets of criteria side by side, those of čl. 24 st. 4, which only st. 3 uses, and those for st. 4. On the a contrario reading the first
set would never be used, because every charge would fall under st. 4 and so st. 5. St. 4 to 6 are thus a second, wider fee for two cases; that st. 4 calls it 'troškove iz stava (3)' is poor drafting.

**The other reading gives no genuine conflict either.** A ban for institutions that meet neither condition would be narrower than st. 3 and prevail as the special rule of the same act
(`ban_settled`, `not_genuine_a_contrario`). Which of the two is right decides whether a budget-financed institution may charge; that is a question of interpretation.
-/

namespace BihLaw.Findings.Bih2110

open BihLaw

/-- A request for the re-use of documents that are not published on the institution's website (st. 1) nor only looked at on its premises (st. 2). -/
structure Case where
  /-- the institution is financed mainly from its own revenue (st. 4 tač. a) -/
  ownRevenue : Bool
  /-- the information secures revenue that covers its costs (st. 4 tač. b) -/
  informationRevenue : Bool
  deriving DecidableEq, Repr

/-- Conduct: the material costs are charged. -/
abbrev Charged := Bool

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

/-- Čl. 34 st. 3 (quoted above): no condition. -/
def everyone : Norm Case Charged :=
  { source := src "čl. 34 st. 3"
    scope := fun _ => True
    deontic := .permission fun _ c => c = true }

/-- Čl. 34 st. 4 (quoted above): one of the two conditions. -/
def exceptional : Norm Case Charged :=
  { source := src "čl. 34 st. 4"
    scope := fun s => s.ownRevenue = true ∨ s.informationRevenue = true
    deontic := .permission fun _ c => c = true }

/-- **The rejection**: two permissions. -/
theorem not_genuine : ¬ GenuineConflict everyone exceptional := fun ⟨_, h⟩ => h.1.2.2

/-- The reading **not** taken: st. 4 a contrario, no charge where neither condition is met. -/
def ban : Norm Case Charged :=
  { source := src "čl. 34 st. 4"
    scope := fun s => ¬ (s.ownRevenue = true ∨ s.informationRevenue = true)
    deontic := .duty fun _ c => c = false }

/-- On that reading they do collide for a budget-financed institution. -/
theorem collide_a_contrario : Collide everyone ban ⟨false, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)),
    true, rfl, fun h => Bool.noConfusion h⟩

theorem ban_settled : Settled ban everyone :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, ⟨true, false⟩, trivial, fun h => h (Or.inl rfl)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_a_contrario : ¬ GenuineConflict everyone ban :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr ban_settled) h

end BihLaw.Findings.Bih2110
