import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1352: time to apply to the public advertisement for a fixed-term post of an employee (namještenik) in Unsko-sanski kanton: eight days (USK čl. 42 st. 5, 79) vs not less than 15 (FBiH Zakon o namještenicima čl. 23 st. 4, 30 st. 7)

Formalized in MH-1010. "USK" is the Zakon o državnoj službi u Unsko-sanskom kantonu, "ZN" the FBiH Zakon o namještenicima u organima
državne službe.

USK:
* čl. 42 st. 5: admission for a fixed term 'vrši se putem javnog konkursa objavljenog na internet stranici organa i jednom dnevnom
  listu velikog tiraža … Prijava se podnosi u roku od osam dana od dana posljednje objave javnog konkursa.' St. 1: temporary or urgent
  work, 'najduže do godinu dana'; st. 2: replacing an absent civil servant.
* čl. 79: 'Odredba člana 42. ovog Zakona … shodno se primjenjuje i na namještenike.' Čl. 94 tač. h fines the head who acts contrary to
  čl. 42 and 79.

ZN:
* čl. 23 st. 4: 'Rok za javni oglas ne može biti kraći od 15 dana računajući od dana objavljivanja oglasa prema stavu 2. ovog člana'
  (st. 2: in at least three daily newspapers).
* čl. 30 st. 7: 'Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od 23. do 26. ovog
  Zakona.' St. 1: temporary work, 'najduže dvije godine'; st. 6: replacing an absent employee.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall.

Modelling choices.
* The situation is one advertised fixed-term post with the days of its publication; the conduct is the last day for applications.
* 'U roku od osam dana' fixes the period; it is no minimum, so an advertisement with a longer one departs from čl. 42 st. 5.
* The two periods start from different events: the last publication (USK) and the publication in three dailies (ZN). The days are
  therefore kept apart. Published everywhere on one day, or less than seven days apart, the two cannot be met
  (`collide_of_less_than_seven`); a head who repeats the publication seven or more days after the dailies meets both
  (`no_collision_if_repeated_later`). Neither law asks for such a second publication.
* 'Shodno' adapts the rule to employees; nothing in an employee's post changes the length of the period.
* The claim is limited to the canton's own administration bodies (USK čl. 1). For cities, municipalities and other services USK čl. 93
  applies the law only 'ako posebnim zakonom nije drugačije propisano', so there it may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1352

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- A fixed-term post of the administration put to public advertisement. -/
structure Advertisement where
  /-- An administration body of the canton itself (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- 'namještenik', not a trainee -/
  employeePost : Bool
  /-- The post is filled to replace an absent employee (USK čl. 42 st. 2, ZN čl. 30 st. 6). -/
  replacement : Bool
  /-- Otherwise: temporary work (USK čl. 42 st. 1, ZN čl. 30 st. 1), for so many months. -/
  months : Nat
  /-- Day of the publication in at least three daily newspapers (ZN čl. 23 st. 2). -/
  dailiesDay : Nat
  /-- Day of the last publication, website and newspapers (USK čl. 42 st. 5). -/
  lastDay : Nat
  deriving DecidableEq, Repr

/-- USK čl. 42 st. 5 through čl. 79 (quoted above).

Conditions encoded: a body of the canton; an employee's post; a fixed term, to replace someone or for at most a year. Compliant: the
last day for applications is the eighth day after the last publication. -/
def cantonal : Norm Advertisement Nat :=
  { source := uskSource "čl. 42 st. 5"
    enacted := 20170816
    scope := fun a => a.cantonalBody = true ∧ a.employeePost = true ∧ (a.replacement = true ∨ a.months ≤ 12)
    deontic := .duty fun a closing => closing = a.lastDay + 8 }

/-- ZN čl. 23 st. 4 through čl. 30 st. 7, with čl. 1 (quoted above).

Conditions encoded: a body of the canton; an employee's post; a fixed term, to replace someone or for at most two years.
Compliant: at least 15 days from the publication in the dailies to the last day for applications. -/
def federal : Norm Advertisement Nat :=
  { source := znSource "čl. 23 st. 4"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ a.employeePost = true ∧ (a.replacement = true ∨ a.months ≤ 24)
    deontic := .duty fun a closing => a.dailiesDay + 15 ≤ closing }

/-- Every advertisement both laws govern collides when its last publication is less than seven days after the dailies. -/
theorem collide_of_less_than_seven (a : Advertisement) (h : cantonal.scope a) (hd : a.lastDay < a.dailiesDay + 7) :
    Collide cantonal federal a := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, ?_⟩, ?_⟩
  · exact h.2.2.elim Or.inl (fun hm => Or.inr (Nat.le_trans hm (by decide)))
  · intro closing ⟨hc, hf⟩
    have hc' : closing = a.lastDay + 8 := hc
    have hf' : a.dailiesDay + 15 ≤ closing := hf
    omega

/-- Witness: a cantonal ministry replaces an employee on long leave; the advertisement appears in three dailies and on its website on
the same day. -/
def witness : Advertisement :=
  { cantonalBody := true, employeePost := true, replacement := true, months := 0, dailiesDay := 0, lastDay := 0 }

/-- In the witness the cantonal law closes the applications on day 8, ZN not before day 15. A person who applies on day 12 is late
under the first and in time under the second. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of_less_than_seven witness ⟨rfl, rfl, Or.inl rfl⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a last publication seven or more days after the dailies lets one closing day meet both. -/
theorem no_collision_if_repeated_later (a : Advertisement) (h : a.dailiesDay + 7 ≤ a.lastDay) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc (a.lastDay + 8) ⟨rfl, show a.dailiesDay + 15 ≤ a.lastDay + 8 by omega⟩

end BihLaw.Findings.Bih1352
