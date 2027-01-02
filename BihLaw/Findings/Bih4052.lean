import BihLaw.Findings.Bih4051

/-!
# BIH-4052: the Agency evicts the tenant of a temporarily confiscated flat itself, with no court order (RS Zakon o oduzimanju imovine čl. 52 st. 5) vs the home is inviolable (Ustav Republike Srpske čl. 24)

Formalized in MH-3546. This module also holds the source of the law 65/18 that `Bih4053` to `Bih4055` use.

**The law** (65/18), čl. 52: st. 2 gives the lease of a temporarily confiscated property to the tenant already there or to the owner. St. 4: when the Agency ends the lease it asks the tenant to move out and hand the property over. St. 5: 'У случају да закупац
не поступи по захтјеву Агенције из става 4. овог члана по протеку отказног рока, исељење закупца непосредно спроводи Агенција, по потреби, уз асистенцију полицијских службеника Министарства унутрашњих послова, а најкасније у року од 72 часа од истека
отказног рока.' A duty with a last hour. No article of the law asks for a court decision or gives a court the power to make one; the code of criminal procedure, which applies 'сходно' (čl. 3 st. 4), knows court orders to search, for evidence or persons
(ZKP čl. 117), and none to evict. Enforcement by a court (Zakon o izvršnom postupku čl. 202, 203) is another procedure, which čl. 52 does not use.

**The Constitution**, čl. 24: st. 1 'Stan je nepovrediv.' St. 2 'Zakonom se može propisati da službeno lice na osnovu naloga suda može ući u stan ili druge prostorije protiv volje njihovog držaoca i izvršiti pretres.' St. 3: without a court decision only
'ako je to neophodno radi hvatanja učinioca krivičnog djela ili radi spasavanja ljudi i imovine'. The protection is the holder's ('držalac'): the words point to possession, so it does not end with the lease.

**Readings** (`Reading`):
* `.anyEntry`, the theorem's: st. 1 protects the home as such, and st. 2 and 3 name the ways in against the holder's will.
* `.searchOnly`: čl. 24 limits entry to search only and leaves an entry to evict to the law. Then nothing collides (`no_collision_if_search_only`). This is the main objection: both paragraphs speak of entering and searching together.
-/

namespace BihLaw.Findings.Bih4052

open Bih3756 (unsettled prevails)
open Bih4051 (constSource)

/-- The RS law on the confiscation of property derived from crime. -/
def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
    gazette := "Službeni glasnik Republike Srpske 65/18", article }

structure Case where
  /-- temporarily confiscated real property that the Agency let to a tenant (čl. 52 st. 1, 2) -/
  letByAgency : Bool
  /-- the Agency ended the lease and asked the tenant to move out (st. 4), and the notice period has run out -/
  noticeExpired : Bool
  /-- the tenant has not moved out (st. 5) -/
  stillThere : Bool
  /-- the property is a home or other premises (Constitution čl. 24 st. 2) -/
  home : Bool
  /-- its holder lets nobody in -/
  againstWill : Bool
  /-- a court has ordered that it may be entered -/
  courtOrder : Bool
  /-- entry is necessary to catch an offender or to save people and property (Constitution čl. 24 st. 3) -/
  catchOrSave : Bool
  deriving Repr

inductive Conduct where
  /-- nobody enters within the 72 hours -/
  | stayOut
  /-- officials enter and put the tenant out -/
  | enterAndEvict
  deriving Repr, DecidableEq

inductive Reading where
  | anyEntry
  | searchOnly
  deriving Repr, DecidableEq

/-- Which conduct čl. 24 accepts against the holder's will. No search is made here, so on `.searchOnly` everything. -/
def Reading.lawful : Reading → Case → Conduct → Prop
  | .anyEntry, s, c => c = .stayOut ∨ s.courtOrder = true ∨ s.catchOrSave = true
  | .searchOnly, _, _ => True

/-- Čl. 52 st. 5 with st. 1, 2 and 4 (quoted above). A tenant who stays and lets nobody in can be put out only by entering. Where the tenant opens the door the duty is the same and čl. 24 is not touched. -/
def evict : Norm Case Conduct :=
  { source := lawSource "čl. 52 st. 5"
    scope := fun s => s.letByAgency = true ∧ s.noticeExpired = true ∧ s.stillThere = true
    deontic := .duty fun _ c => c = .enterAndEvict }

/-- Constitution čl. 24 st. 1 to 3 (quoted above). -/
def inviolable (r : Reading) : Norm Case Conduct :=
  { source := constSource "čl. 24"
    scope := fun s => s.home = true ∧ s.againstWill = true
    deontic := .duty fun s c => r.lawful s c }

def witness : Case := ⟨true, true, true, true, true, false, false⟩

theorem law_applies : evict.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem const_applies (r : Reading) : (inviolable r).applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- The witness in words: a flat was temporarily confiscated and let to its owner, who lives in it. The Agency ends the lease; the notice period runs out; the owner stays and lets nobody in. No court has ordered anything about entry, no offender is being
caught and nothing is in danger. The Agency must put the owner out within 72 hours, if needed with the police; the Constitution keeps the home closed to them. -/
theorem conflict : GenuineConflict evict (inviolable .anyEntry) :=
  ⟨witness, ⟨law_applies, const_applies _, by
    rintro c ⟨hc, h⟩
    subst hc
    rcases h with h | h | h
    · exact Conduct.noConfusion h
    · exact Bool.noConfusion h
    · exact Bool.noConfusion h⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails : Prevails (inviolable .anyEntry) evict witness :=
  prevails rfl rfl rfl id id (const_applies _) law_applies

/-! ## Controls -/

/-- If čl. 24 limits entry to search only, nothing collides. -/
theorem no_collision_if_search_only (s : Case) : ¬ Collide evict (inviolable .searchOnly) s :=
  fun h => h.2.2 .enterAndEvict ⟨rfl, trivial⟩

/-- If a court had ordered the entry, nothing would collide: the law's silence on such an order is what makes the case. -/
theorem no_collision_if_court_order (r : Reading) (s : Case) (ho : s.courtOrder = true) : ¬ Collide evict (inviolable r) s := by
  intro h
  refine h.2.2 .enterAndEvict ⟨rfl, ?_⟩
  cases r
  · exact .inr (.inl ho)
  · trivial

/-- Where the tenant opens the door, čl. 24 is not touched. -/
theorem no_collision_if_let_in (r : Reading) (s : Case) (h : s.againstWill = false) : ¬ Collide evict (inviolable r) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih4052
