import BihLaw.Defeasible

/-!
# BIH-2347, cross-check (MH-2742): one copy of the completed birth report goes back to the health institution (FBiH Pravilnik čl. 9 st. 2 tač. 1) vs processing only on a ground of the state data protection law čl. 8 st. 1, 2

Written from the claim and the corpus only, before the first formalization was opened.

* Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti (68/12, 83/14), "PR":
  * čl. 5 st. 1, 5: the doctor fills in the first part (the birth), in 'tri istovjetna primjerka'; čl. 7 st. 4: 'Kada matičar primi prijavu …, dužan je u prijavu upisati podatke o roditeljima djeteta (drugi dio
    prijave)', from their documents (čl. 8).
  * čl. 9 st. 1: 'Kada matičar upiše podatke o roditeljima djeteta u prijavu rođenja djeteta …, dužan je sve podatke iz te prijave … upisati u matičnu knjigu rođenih.'
  * čl. 9 st. 2: 'Nakon toga matičar postupa na sljedeći način: 1) jedan primjerak prijave rođenja djeteta dostavlja zdravstvenoj ustanovi koja je prijavu dostavila matičaru;'
* Zakon o zaštiti ličnih podataka (12/25), "ZZLP":
  * čl. 8 st. 1: 'Obrada ličnog podatka je zakonita samo ako je ispunjen najmanje jedan od sljedećih uslova': a) saglasnost; b) ugovor; c) 'neophodna radi poštovanja pravnih obaveza kontrolora podataka'; d) ključni
    interesi; e) 'neophodna za izvršenje zadatka koji se obavlja u javnom interesu ili u okviru izvršavanja službenih ovlaštenja'; f) legitimni interesi, 'Ova tačka se ne primjenjuje na obradu koju rade javni organi
    pri obavljanju svojih poslova.'
  * čl. 8 st. 2: 'Pravni osnov za obradu ličnog podatka iz stava (1) tač. c) i e) ovog člana utvrđuje se zakonima institucija BiH, entiteta i kantona …'
  * čl. 4 tač. c: 'obrada' includes 'otkrivanje prijenosom'; tač. i: 'javni organ' includes every executive body at all levels. čl. 5 st. 1: automated processing, or data in a filing system or meant for one; st. 2:
    not a natural person's household activity; st. 3: Part Two not for competent bodies in criminal matters.
  * čl. 116 st. 2: processing already begun is aligned within two years. čl. 120: applied 210 days after entry into force (8. 3. 2025).

**Laws searched for a ground.** Zakon o matičnim knjigama (37/12, 80/14, 96/16): čl. 15 st. 1 and čl. 79 st. 5 have the institution report the birth to the registrar; čl. 64, 67 and 68 say who gets data or insight,
and name no health institution; nothing sends the parents' data to it. Its čl. 79 st. 2 lets the minister prescribe 'postupak i obrazac prijave rođenja djeteta'. Zakon o evidencijama u oblasti zdravstva (37/12): čl. 39
lists what medical documentation holds on the patient, čl. 19 what the record of births holds (no data on the father), and neither has the registrar send anything.

**The reading.** The mandate of čl. 79 st. 2 is not itself the ground 'utvrđen zakonima': it names neither this disclosure nor its recipient, while čl. 8 st. 3 has that law prescribe 'subjekti kojima se lični podaci mogu
otkriti'. That is an inference; `no_collision_if_mandate_is_ground` proves the other reading.

**ZMK čl. 69** ('Primjena Zakona o zaštiti ličnih podataka odnosi se samo na slučajeve izdavanja, korištenja i čuvanja …, a upis, ispravka i promjena … isključivo na način utvrđen u članu 2. stav 3.') takes out the
entry in the register. The delivery comes after the entry, so it is not reached.

**Priority.** An entity bylaw and a state law: two legal orders, and neither text yields to the other.
-/

namespace BihLaw.Findings.Bih2347CrossCheck

/-- A registrar holding a birth report, and the processing of a parent's data that its delivery would be. -/
structure Case where
  /-- PR čl. 7 st. 1, 2: a health institution delivered the report. -/
  fromInstitution : Bool
  /-- PR čl. 7 st. 4, čl. 9 st. 1: the parents' data were entered in the report. -/
  parentsEntered : Bool
  /-- PR čl. 9 st. 1, 2 ('Nakon toga'): all data were entered in the register of births. -/
  registered : Bool
  /-- ZZLP čl. 5 st. 1: processed automatically, or in (or meant for) a filing system. -/
  automatedOrFiled : Bool
  /-- ZZLP čl. 5 st. 2: a natural person's purely personal or household activity. -/
  household : Bool
  /-- ZZLP čl. 5 st. 3: processing by a competent body for criminal matters. -/
  criminalMatters : Bool
  /-- ZZLP čl. 120: the law is already applied. -/
  lawApplied : Bool
  /-- ZZLP čl. 116 st. 2: this processing had begun before, and the two years still run. -/
  begunBefore : Bool
  /-- čl. 8 st. 1 a: the parent consented. A parent's act, so part of the situation and not of the registrar's conduct. -/
  consent : Bool
  /-- čl. 8 st. 1 b: necessary for a contract with the parent. -/
  contract : Bool
  /-- čl. 8 st. 1 d: necessary to protect vital interests. -/
  vital : Bool
  /-- čl. 8 st. 1 c or e: necessary for a legal obligation, a public task or official powers. -/
  obligationOrTask : Bool
  /-- čl. 8 st. 2: a law itself lays down the ground for this delivery. -/
  laidDownByLaw : Bool
  /-- A law only lets a minister prescribe the procedure (ZMK čl. 79 st. 2). -/
  mandateOnly : Bool
  /-- čl. 8 st. 1 f, first sentence: necessary for legitimate interests that are not overridden. -/
  legitimate : Bool
  /-- čl. 8 st. 1 f, last sentence, with čl. 4 tač. i: done by a public body in its work. -/
  publicBody : Bool
  deriving Repr, DecidableEq

/-- What the registrar does with the first copy. -/
structure Conduct where
  delivers : Bool
  /-- The copy delivered shows the parents' data, as entered. -/
  withParents : Bool
  deriving Repr, DecidableEq

/-- PR čl. 9 st. 2 tač. 1. Conditions: a report from a health institution, the parents' data entered, the entry in the register made. Duty: deliver one copy of the report. The three copies are identical (čl. 5 st. 5)
and st. 1 has the report hold both parts, so a copy without the second part is not a copy of it. In force 16. 8. 2012 (68/12; 83/14 did not change čl. 9). -/
def returnCopy : Norm Case Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti",
        gazette := "Službene novine Federacije BiH 68/12, 83/14", article := "čl. 9 st. 2 tač. 1" }
    enacted := 20120816
    scope := fun s => s.fromInstitution = true ∧ s.parentsEntered = true ∧ s.registered = true
    deontic := .duty fun _ c => c.delivers = true ∧ c.withParents = true }

def zzlp (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- The grounds of čl. 8 st. 1, items c and e read with st. 2; `mandate` says whether a mere mandate to a minister counts as a ground laid down by a law. -/
def Ground (mandate : Bool) (s : Case) : Prop :=
  s.consent = true ∨ s.contract = true ∨ s.vital = true ∨
  (s.obligationOrTask = true ∧ (s.laidDownByLaw = true ∨ (mandate = true ∧ s.mandateOnly = true))) ∨
  (s.legitimate = true ∧ s.publicBody = false)

/-- ZZLP čl. 8 st. 1 with st. 2. Conditions: the law's field (čl. 5) and its application (čl. 120). Exception: processing already begun (čl. 116 st. 2). Duty: disclose the data only on a ground. -/
def lawfulOnly (mandate : Bool) : Norm Case Conduct :=
  { source := zzlp "čl. 8 st. 1, 2"
    enacted := 20250308
    scope := fun s => s.automatedOrFiled = true ∧ s.household = false ∧ s.criminalMatters = false ∧ s.lawApplied = true
    exceptions := [{ source := zzlp "čl. 116 st. 2", holds := fun s => s.begunBefore = true }]
    deontic := .duty fun s c => c.delivers = true ∧ c.withParents = true → Ground mandate s }

/-- A child is born in a hospital in 2026 and the hospital sends the report. The registrar enters the data of both parents and makes the entry. The father has not agreed that his data go to the hospital. The records are
filed, no law lays this delivery down, and the registrar is an executive body. The processing of this family's data begins now. -/
def witness : Case :=
  { fromInstitution := true, parentsEntered := true, registered := true, automatedOrFiled := true, household := false,
    criminalMatters := false, lawApplied := true, begunBefore := false, consent := false, contract := false, vital := false,
    obligationOrTask := true, laidDownByLaw := false, mandateOnly := true, legitimate := true, publicBody := true }

theorem no_ground : ¬ Ground false witness := by simp [Ground, witness]

/-- In `witness` the rulebook has the registrar send the hospital a copy with the parents' data, and čl. 8 forbids it: no consent, contract or vital interest, no law that lays the ground down, and item f is closed to
public bodies. An entity bylaw and a state law, neither yielding: no reconciling rule decides. -/
theorem conflict : GenuineConflict returnCopy (lawfulOnly false) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [lawfulOnly, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro c hc
    exact no_ground (hc.2 hc.1)
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- The reading not taken: the mandate of ZMK čl. 79 st. 2 is ground enough. Then nothing collides where the delivery serves a duty or task. -/
theorem no_collision_if_mandate_is_ground (s : Case) (hm : s.mandateOnly = true) (ht : s.obligationOrTask = true) :
    ¬ Collide returnCopy (lawfulOnly true) s := fun h =>
  h.2.2 ⟨true, true⟩ ⟨⟨rfl, rfl⟩, fun _ => .inr (.inr (.inr (.inl ⟨ht, .inr ⟨rfl, hm⟩⟩)))⟩

/-- Nothing collides where a ground exists, for instance the parent's consent or a law that lays the delivery down. -/
theorem no_collision_with_ground (s : Case) (hg : Ground false s) : ¬ Collide returnCopy (lawfulOnly false) s := fun h =>
  h.2.2 ⟨true, true⟩ ⟨⟨rfl, rfl⟩, fun _ => hg⟩

/-- Nothing collides for processing begun before, while the two years of čl. 116 st. 2 run. -/
theorem no_collision_if_begun (s : Case) (hb : s.begunBefore = true) : ¬ Collide returnCopy (lawfulOnly false) s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, hb⟩

/-- The other reading of the copy: one without the parents' data would do. Then both duties can be met. -/
def returnAnyCopy : Norm Case Conduct := { returnCopy with deontic := .duty fun _ c => c.delivers = true }

theorem no_collision_if_redacted_copy_suffices (s : Case) : ¬ Collide returnAnyCopy (lawfulOnly false) s := fun h =>
  h.2.2 ⟨true, false⟩ ⟨rfl, fun hc => by cases hc.2⟩

end BihLaw.Findings.Bih2347CrossCheck
