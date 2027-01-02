import BihLaw.Findings.Bih2657

/-!
# BIH-4009: a school employee in Županija Zapadnohercegovačka finally found guilty of a listed offence must lose the employment (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 77 st. 9, u srednjoj školi čl. 86 st. 9) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. b)

Formalized in MH-3531, with the shared model of BIH-2657 (`BihLaw/Findings/Bih2657.lean`: the federal duty, Krivični zakon ("KZ") čl. 14 st. 2, 117 and 118,
quoted there; the conduct; the reasons for the reading taken) and the sanctions and the deletion of a conviction of BIH-1792. This module adds the offence,
since the two laws list kinds of offences and do not look at the punishment.

**The cantonal laws.** Zakon o odgoju i obrazovanju u osnovnoj školi, Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 17/24; Zakon o odgoju i
obrazovanju u srednjoj školi, 20/17, 11/24, 13/24 (ispravka). Both paragraphs were added by the amending laws in 11/24 (čl. 12 st. 5 and čl. 14 st. 6), in
force on 5. 6. 2024. They say the same:
* 'Školski odbor je dužan donijeti odluku o prestanku radnog odnosa zaposleniku škole ako bude pravomoćno proglašen krivim za kaznena djela protiv života i
  tijela, kaznena djela protiv spolne slobode i ćudoređa i kaznena djela protiv zdravlja ljudi i imovine iz Kaznenog zakona Federacije BiH.'
* The next paragraph orders a suspension on the indictment (BIH-2684). The paragraph before says that employment ends 'u skladu s općim propisima o radu i s
  ovim Zakonom' (secondary school: 'sukladno općim propisima o radu i ovim Zakonom').

**Is the end of employment the board must decide on a legal consequence of the conviction? Yes, as for BIH-2216 and BIH-2657 to 2659.** The board 'je dužan'; the
only ground is the final finding of guilt; nothing is left to weigh; and KZ čl. 118 st. 1 tač. b names this very loss. The decision only carries out what the
law attaches to the judgment (KZ čl. 117 st. 3, 'nastupaju po sili zakona'). The two cases left open differ on this point: in BIH-2656 the law does not say
that the council is bound, and in BIH-2664 the penalty comes at the end of disciplinary proceedings that establish a breach of duty. Here there is a word of
duty and no such proceeding. It is an inference, no express clause; on the other reading nothing collides (`no_conflict_if_not_consequence`).

Modelling choices.
* 'Proglašen krivim': every judgment that finds guilt, whatever follows: prison, a fine, a suspended sentence, a remitted punishment (Zakon o krivičnom
  postupku FBiH čl. 300). Not a court admonition: it is given by a ruling whose operative part names only the admonition and the offence (čl. 356 st. 1,
  čl. 357 st. 2). Corrected in the cross-check MH-3947; the module first counted it in. No witness rests on it.
* 'Zdravlja ljudi i imovine' is read as two chapters of KZ ('protiv zdravlja ljudi', 'protiv imovine'). It may mean something else (KZ also has a chapter
  'protiv opće sigurnosti ljudi i imovine'); the witness is an offence against 'život i tijelo', so nothing rests on it.
* The duty is modelled only while the conviction is not deleted (KZ čl. 125 st. 7), in favour of no conflict.
* `indictmentConfirmed`, `maxPrisonMonths` and `headInOffice` of the shared situation type play no part in these two duties.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4009

open BihLaw Bih1792 Bih2657

/-- The chapter of KZ the offence belongs to. -/
inductive Chapter where
  /-- 'protiv života i tijela'. -/
  | lifeAndBody
  /-- 'protiv spolne slobode i ćudoređa'. -/
  | sexualFreedomAndMorality
  /-- 'protiv zdravlja ljudi'. -/
  | healthOfPeople
  /-- 'protiv imovine'. -/
  | property
  | other
  deriving Repr, DecidableEq

/-- A person working in a school who was finally found guilty, with the chapter of the offence. -/
structure Employee where
  person : Person
  chapter : Chapter
  deriving Repr

/-- The federal duty of BIH-2657, read on employees: the kind of offence plays no part in it. -/
def onEmployee (n : Norm Person Measure) : Norm Employee Measure :=
  { source := n.source
    enacted := n.enacted
    scope := fun e => n.scope e.person
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun e => x.holds e.person }
    overrides := n.overrides
    yields := n.yields
    outranks := n.outranks
    deontic := match n.deontic with
      | .duty f => .duty fun e m => f e.person m
      | .permission f => .permission fun e m => f e.person m }

/-- KZ čl. 117 st. 2 with čl. 118 st. 1 tač. b, under a reading of the common questions: after a fine, a court admonition, a suspended sentence or a remitted
punishment the employment may not be ended because of the conviction. -/
def federalOn (r : Reading) : Norm Employee Measure := onEmployee (federalUnder r)

/-- The offences both laws list. -/
def Listed (c : Chapter) : Prop := c ≠ .other

/-- The shape of the two paragraphs (quoted above). Conditions: employed in the school; finally found guilty, whatever the sanction (a court admonition
is no such judgment); an offence of a listed chapter of KZ; the conviction not deleted. Compliant: the employment is ended because of it. -/
def endOfEmployment (src : Source) : Norm Employee Measure :=
  { source := src
    enacted := 20240605
    scope := fun e => e.person.employed = true ∧ e.person.conviction.sanction ≠ .admonition ∧ Listed e.chapter ∧ ¬ e.person.conviction.Deleted
    deontic := .duty fun _ m => EndsEmployment m }

/-- Primary schools, čl. 77 st. 9. -/
def primary : Norm Employee Measure :=
  endOfEmployment
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
      gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 17/24", article := "čl. 77 st. 9" }

/-- Secondary schools, čl. 86 st. 9. -/
def secondary : Norm Employee Measure :=
  endOfEmployment
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi",
      gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 13/24 (ispravka)", article := "čl. 86 st. 9" }

/-- Every adult employee with an offence of a listed chapter, a sanction KZ čl. 117 st. 2 names (a court admonition aside) and a conviction not deleted is a genuine conflict. -/
theorem genuineAt {src : Source} (canton : String) (hj : src.jurisdiction = .canton canton) (e : Employee) (he : e.person.employed = true)
    (hg : e.person.conviction.sanction ≠ .admonition) (hl : Listed e.chapter) (hs : e.person.conviction.sanction.NoConsequence) (hd : ¬ e.person.conviction.Deleted)
    (hy : e.person.specialLawForYoung = false) : GenuineConflictAt (federalOn taken) (endOfEmployment src) e := by
  refine ⟨⟨⟨⟨rfl, rfl, hs, .inl he⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨he, hg, hl, hd⟩, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  · intro x hx
    simp only [federalOn, onEmployee, federalUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at hx
    subst hx
    intro h
    exact Bool.false_ne_true (hy.symm.trans h)
  · rintro m ⟨⟨hf, _⟩, hm⟩
    exact Bool.false_ne_true (hf.symm.trans hm)

/-- An adult teacher found guilty of light bodily injury (KZ čl. 173 st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine', an offence of the chapter
'protiv života i tijela'), the judgment just final: the fine not yet paid, or the probation still running. -/
def teacher (s : Sanction) : Employee :=
  { person := { convictedOfTheft false s with maxPrisonMonths := 12 }, chapter := .lifeAndBody }

theorem teacher_genuineAt {src : Source} (hj : src.jurisdiction = .canton "Zapadnohercegovački") (s : Sanction) (hg : s ≠ .admonition) (hs : s.NoConsequence) :
    GenuineConflictAt (federalOn taken) (endOfEmployment src) (teacher s) :=
  genuineAt _ hj _ rfl hg (by simp [Listed, teacher]) hs (convictedOfTheft_not_deleted false s) rfl

/-- The witness in words: a teacher of a primary school, an adult, is fined for light bodily injury by a judgment that has just become final. They were 'pravomoćno
proglašen krivim' for an offence against life and body, so čl. 77 st. 9 orders the school board to end the employment; KZ čl. 117 st. 2 with čl. 118 st. 1
tač. b lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict (federalOn taken) primary :=
  ⟨_, teacher_genuineAt rfl .fine (by decide) trivial⟩

/-- The same teacher with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict (federalOn taken) primary :=
  ⟨_, teacher_genuineAt rfl .suspended (by decide) trivial⟩

/-- The same for a teacher of a secondary school who is fined (čl. 86 st. 9). -/
theorem conflict_secondary : GenuineConflict (federalOn taken) secondary :=
  ⟨_, teacher_genuineAt rfl .fine (by decide) trivial⟩

/-- And with a suspended sentence. -/
theorem conflict_secondary_suspended : GenuineConflict (federalOn taken) secondary :=
  ⟨_, teacher_genuineAt rfl .suspended (by decide) trivial⟩

/-! ## Where nothing collides, and the readings not taken -/

/-- After a prison sentence KZ čl. 117 st. 2 does not speak, and nothing collides. -/
theorem no_collision_after_prison (n : Norm Employee Measure) {e : Employee} (hp : e.person.conviction.sanction.IsPrison) :
    ¬ Collide (federalOn taken) n e := by
  rintro ⟨hf, _⟩
  have h1 : e.person.conviction.sanction.NoConsequence := hf.1.2.2.1
  cases hs : e.person.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- If the end of employment the board must decide on were no legal consequence of the conviction, nothing would collide. -/
theorem no_conflict_if_not_consequence (b : Bool) (n : Norm Employee Measure) : ¬ GenuineConflict (federalOn ⟨false, b⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- If the general part of KZ did not address cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (n : Norm Employee Measure) : ¬ GenuineConflict (federalOn ⟨b, false⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

end BihLaw.Findings.Bih4009
