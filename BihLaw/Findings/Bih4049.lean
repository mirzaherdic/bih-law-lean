import BihLaw.Defeasible

/-!
# BIH-4049: the form of a pharmacy's record of medicines, Županija Zapadnohercegovačka

* Cantonal Zakon o ljekarničkoj djelatnosti (KL; Narodne novine Županije Zapadnohercegovačke 6/21) čl. 47 st. 1: 'Evidencije u ljekarni vode se upisivanjem podataka u dokumentaciju
  ljekarne i druge oblike materijalnih i financijskih evidencija određenih pozitivnim propisima.' St. 3: 'Dokumentacija se može voditi ručno ili elektronski.' Čl. 49 st. 1: 'Obvezna dokumentacija
  je: … f) evidencija o nabavama i o potrošnji lijekova.' Čl. 50 st. 2: the book of narcotics is kept by hand.
* FBiH Zakon o evidencijama u oblasti zdravstva (FE; Službene novine Federacije BiH 37/12) čl. 6 st. 2: 'Subjekti iz stava 1. ovog člana smatraju se izvještajnim jedinicama koje su dužne
  voditi evidencije u pisanoj i elektronskoj formi …' Čl. 26 st. 1: 'Evidencija o prometu i potrošnji lijekova obavezno sadrži sljedeće podatke: … i) ukupno nabavljenu i izdatu količinu gotovog
  lijeka …' St. 2: 'Evidenciju iz stava 1. ovog člana dužne su voditi apoteke zdravstvene ustanove, bolničke apoteke i apoteke u privatnoj praksi.' Čl. 74: 'Upisivanje, vođenje i obrada određenih
  činjenica i podataka … obavlja se, po pravilu, kontinuirano na osnovu jedinstvenih propisanih programa za elektronsku obradu.'

**'U pisanoj i elektronskoj formi' is read as both forms.** 'I' joins two things the units are 'dužne' to do, and čl. 64 st. 2 repeats it for storage ('u pisanom i elektronskom obliku'). A law that leaves the
choice says 'ili' (KL čl. 47 st. 3). Against it: čl. 63 st. 4 speaks of documentation 'nezavisno od oblika' in which it is kept ('papir, mikrofilm, … elektronski zapisi'), which fits either form. An
inference; if one form is enough nothing collides (`no_collision_if_either_form`).

**Čl. 74** makes electronic entry the rule ('po pravilu'). It speaks of how data are entered and processed, gives no body a power to exempt and names no case. Exceptions for single cases
leave the collision for an ordinary pharmacy (`conflict_with_single_exceptions`). If čl. 74 freed every pharmacy from the electronic form, the choice to keep the record only electronically would
still meet the written form (`conflict_if_electronic_form_optional`).

**One record or two.** Both laws mean what the pharmacy bought and dispensed. If the cantonal record were the pharmacy's own paper and FE's another, each could be kept in its own form
(`no_collision_if_two_records`). Read as one: KL čl. 47 st. 1 takes in the records other regulations lay down, and FE čl. 7 has the record kept by entries in the documentation.

**Priority.** Two legal orders and no clause, so the later cantonal law does not prevail. The federal pharmacy law (40/10) čl. 48 st. 3 has the words of KL čl. 47 st. 3; there FE is later and prevails for
this record (MH-2857), so federal law gives the pharmacy no choice either.
-/

namespace BihLaw.Findings.Bih4049

open BihLaw

def records (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o evidencijama u oblasti zdravstva", gazette := "Službene novine Federacije BiH 37/12", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o ljekarničkoj djelatnosti"
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21", article := article }

inductive Record where
  /-- Medicines bought and used (KL čl. 49 st. 1 f; FE čl. 26 st. 1). -/
  | medicines
  /-- The book of narcotics (KL čl. 50; FE čl. 29 leaves it to other laws). -/
  | narcotics
  | otherDocumentation
  deriving DecidableEq, Repr

/-- A pharmacy and one of its records. -/
structure Case where
  /-- A pharmacy as a health institution, a hospital pharmacy or one in private practice (KL čl. 3 st. 2; FE čl. 26 st. 2). -/
  isPharmacy : Bool
  inCanton : Bool
  record : Record
  /-- Something in this single case keeps the pharmacy from electronic entry, and čl. 74 is read as excusing it. -/
  singleExcuse : Bool

/-- How the record is kept. -/
structure Keeping where
  byHand : Bool
  electronic : Bool
  deriving DecidableEq, Repr

/-- KL čl. 47 st. 3 with čl. 49 st. 1 f) (quoted above). Conditions encoded: a pharmacy of the canton and a record that is part of its documentation. Exception: čl. 50 st. 2. What is allowed: to keep it
by hand, or electronically. -/
def choice : Norm Case Keeping :=
  { source := cantonal "čl. 47 st. 3, čl. 49 st. 1 tač. f"
    enacted := 20210408
    scope := fun s => s.isPharmacy = true ∧ s.inCanton = true
    exceptions := [{ source := cantonal "čl. 50 st. 2", holds := fun s => s.record = .narcotics }]
    deontic := .permission fun _ k => k.byHand = true ∨ k.electronic = true }

/-- FE čl. 6 st. 2 with čl. 26 st. 2 (quoted above). Conditions encoded: a pharmacy, anywhere in the Federation, and the record of medicines. `form` is what the words on the form ask. -/
def dutyWith (form : Case → Keeping → Prop) : Norm Case Keeping :=
  { source := records "čl. 6 st. 2, čl. 26 st. 2"
    enacted := 20120511
    scope := fun s => s.isPharmacy = true ∧ s.record = .medicines
    deontic := .duty form }

/-- The reading adopted: both forms. -/
def duty : Norm Case Keeping := dutyWith fun _ k => k.byHand = true ∧ k.electronic = true

/-- Witness: an ordinary pharmacy in Široki Brijeg that keeps its record of medicines bought and dispensed in a book, by hand, and not electronically. -/
def witness : Case := { isPharmacy := true, inCanton := true, record := .medicines, singleExcuse := false }

theorem choice_applies : choice.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e h
  simp only [choice, List.mem_cons, List.not_mem_nil, or_false] at h
  subst h
  simp [witness]

/-- The canton lets the pharmacy keep the record by hand alone; the federal law also asks for the electronic form. -/
theorem conflict : GenuineConflict choice duty :=
  ⟨witness, ⟨choice_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, false⟩, Or.inl rfl, fun h => Bool.noConfusion h.2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 74 excused single cases from the electronic form, the conflict would stay for an ordinary pharmacy. -/
theorem conflict_with_single_exceptions :
    GenuineConflict choice (dutyWith fun s k => k.byHand = true ∧ (k.electronic = true ∨ s.singleExcuse = true)) :=
  ⟨witness, ⟨choice_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, false⟩, Or.inl rfl,
      fun h => h.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if 'i' let the pharmacy take either form, nothing would collide. -/
theorem no_collision_if_either_form (s : Case) : ¬ Collide choice (dutyWith fun _ k => k.byHand = true ∨ k.electronic = true) s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

/-- Control: if čl. 74 freed every pharmacy from the electronic form, the other half of the choice would collide: a record kept only electronically, unless that counts as the written
form. -/
theorem conflict_if_electronic_form_optional : GenuineConflict choice (dutyWith fun _ k => k.byHand = true) :=
  ⟨witness, ⟨choice_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨false, true⟩, Or.inr rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if the cantonal choice were only about a record of the pharmacy's own, other than the one FE asks for, no case would fall under both. -/
theorem no_collision_if_two_records (s : Case) :
    ¬ Collide { choice with scope := fun s => s.isPharmacy = true ∧ s.inCanton = true ∧ s.record = .otherDocumentation } duty s :=
  fun ⟨ha, hb, _⟩ => Record.noConfusion (ha.1.2.2.symm.trans hb.1.2)

/-- Control: a pharmacy that keeps the record in both forms stays within the cantonal choice and meets the federal duty, so this is a permission against a duty. -/
theorem both_forms_honour_both : ∃ k : Keeping, (k.byHand = true ∨ k.electronic = true) ∧ (k.byHand = true ∧ k.electronic = true) :=
  ⟨⟨true, true⟩, Or.inl rfl, rfl, rfl⟩

end BihLaw.Findings.Bih4049
