import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3666: court-fixed maintenance left unpaid so that a helpless relative is in a hard position: a fine or prison from the general minimum (Brčko Krivični zakon čl. 219 st. 1, 2) vs three months to three years (čl. 217 st. 1); with health gravely impaired at most three years (čl. 219) vs one to eight (čl. 217 st. 2)

The Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2655.

The law: 'Ko ne izdržava lice koje je po zakonu dužan da izdržava, a ta dužnost je utvrđena izvršnom sudskom odlukom ili izvršnim poravnanjem pred sudom ili drugim nadležnim
organom i to na način, u visini i u rokovima kako je to odlukom odnosno poravnanjem utvrđeno, kaznit će se novčanom kaznom ili kaznom zatvora do dvije godine.' (čl. 219 st. 1).
'Ako su usljed djela iz stava 1 ovog člana nastupile teške posljedice za izdržavano lice, učinilac će se kazniti kaznom zatvora do tri godine.' (st. 2). 'Neće se kazniti učinilac
djela iz stava 1 ovog člana ako iz opravdanih razloga nije davao izdržavanje.' (st. 4). 'Ko grubim kršenjem svojih zakonskih porodičnih obaveza ostavi u teškom položaju člana
porodice koji nije u stanju da se sam o sebi stara, kaznit će se kaznom zatvora od tri mjeseca do tri godine.' (čl. 217 st. 1). 'Ako je krivičnim djelom iz stava 1 ovoga člana
prouzrokovana smrt člana porodice koji je ostavljen u teškom položaju, ili je teško tjelesno ozlijeđen, ili mu je zdravlje teško narušeno, učinilac će se kazniti kaznom zatvora
od jedne do osam godina.' (st. 2). A child is a member of the family (čl. 2 st. 26, 'krvni srodnik u pravoj liniji').

Modelling choices.
* Maintenance is a statutory family duty: Porodični zakon Brčko distrikta Bosne i Hercegovine čl. 121 st. 1, čl. 194 ('Roditelji su dužni izdržavati maloljetno dijete').
* Open terms. 'Grubim kršenjem', 'u teškom položaju' (čl. 217) and 'iz opravdanih razloga' (čl. 219 st. 4) are for the court: hypotheses of both theorems. For the first, čl. 136
  st. 3 of the Porodični zakon, on taking away parental care, counts maintenance unpaid for more than three months as gross neglect; that is an indication, no definition for this
  code. They are asked of the omission and its effect (`Neglect`), not of whether a judgment exists, which čl. 217 does not mention.
* 'Teške posljedice' (čl. 219 st. 2) is open too, and may already be met by the hard position of čl. 217 st. 1. No hypothesis is needed: both bands of čl. 219 stand in one norm. A
  month of prison is within each of them, five years above both.
* Specialty. The conditions cross: čl. 219 asks for no hard position and no helplessness (an adult student left without the monthly sum); čl. 217 for no decision or settlement.
* Čl. 219 as the rule for every case of unpaid maintenance fixed by a decision (its st. 2 grades the consequences for the dependant itself) would leave no collision:
  `no_collision_if_maintenance_special`. The strongest objection from the text; not taken, since no words take such a case out of čl. 217. If instead only the cases
  of čl. 217 under a decision were compared, čl. 217 would be the narrower and prevail: `settled_if_compared_in_part`. Nothing in it divides it so.
* One offence described twice (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person, the same omission, the same dependant and the
  same want, in one chapter. The decision is a condition of čl. 219 and no second harm: a settlement suffices too. Were they two: `no_collision_if_two`.
* Mitigation (čl. 50, 51 st. 1 tač. e) brings the floor of three months down to 30 days: the first witness has no ground for it. The second sentence is above a ceiling, which
  mitigation never lifts.
* Conduct: the punishment the court determines for the act. A band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to
  stay within it. As two duties only, overlapping bands would not collide. Prison lasts from 30 days, written as one month, to 20 years (čl. 43 st. 1).
* Priority: one act, so posterior does not order the two, though 14/24 worded čl. 219; neither article names the other; the conditions cross.
-/

namespace BihLaw.Findings.Bih3666

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- An article of the Krivični zakon. -/
def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The omission and its effect, as the court weighs them. -/
structure Neglect where
  /-- For how many months the duty was not met. -/
  months : Nat
  /-- The offender had the means to meet it. -/
  hadMeans : Bool
  /-- The other person had food and heating from someone else. -/
  providedByOthers : Bool
  deriving DecidableEq, Repr

/-- 'Grubim kršenjem svojih zakonskih porodičnih obaveza' (čl. 217 st. 1). -/
def gross : OpenTerm Neglect :=
  { term := "grubim kršenjem"
    source := kzSource "čl. 217 st. 1"
    decidedBy := "the criminal court"
    why := "the code does not say when a breach of family duties is gross" }

/-- 'U teškom položaju' (čl. 217 st. 1). -/
def hardPosition : OpenTerm Neglect :=
  { term := "u teškom položaju"
    source := kzSource "čl. 217 st. 1"
    decidedBy := "the criminal court"
    why := "the code gives no measure of a hard position" }

/-- 'Iz opravdanih razloga' (čl. 219 st. 4). -/
def justified : OpenTerm Neglect :=
  { term := "iz opravdanih razloga"
    source := kzSource "čl. 219 st. 4"
    decidedBy := "the criminal court"
    why := "the code does not list the reasons that justify not paying maintenance" }

/-- 'Teške posljedice za izdržavano lice' (čl. 219 st. 2). No theorem assumes an answer. -/
def graveConsequences : OpenTerm Neglect :=
  { term := "teške posljedice"
    source := kzSource "čl. 219 st. 2"
    decidedBy := "the criminal court"
    why := "the code does not say which consequences for the dependant are grave" }

/-- Someone does not meet a family duty towards another person. -/
structure Case where
  neglect : Neglect
  /-- They break a statutory family duty (čl. 217 st. 1). -/
  breaksFamilyDuty : Bool
  /-- The other is a member of the family (čl. 2 st. 26). -/
  familyMember : Bool
  /-- The other cannot take care of themselves (čl. 217 st. 1). -/
  helpless : Bool
  /-- The duty not met is to maintain a person whom the law obliges them to maintain (čl. 219 st. 1). -/
  unpaidMaintenance : Bool
  /-- That duty is laid down by an enforceable decision or settlement and not met as laid down there (čl. 219 st. 1). -/
  fixedByDecision : Bool
  /-- The other died, was gravely injured or their health was gravely impaired (čl. 217 st. 2). -/
  graverOutcome : Bool
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 219 st. 1. -/
def Unpaid (s : Case) : Prop := s.unpaidMaintenance = true ∧ s.fixedByDecision = true

/-- The conditions of čl. 217 st. 1. -/
def Abandons (s : Case) : Prop :=
  s.breaksFamilyDuty = true ∧ s.familyMember = true ∧ s.helpless = true ∧ gross.Holds s.neglect ∧ hardPosition.Holds s.neglect

/-- The bands of čl. 219: st. 2 with grave consequences, st. 1 without. -/
def band219 (s : Case) (p : Punishment) : Prop :=
  (graveConsequences.Holds s.neglect → prisonFromTo 1 36 p) ∧ (¬ graveConsequences.Holds s.neglect → fineOrPrisonTo 24 p)

/-- Čl. 219 st. 4, quoted above. -/
def excused : Exception Case := { source := kzSource "čl. 219 st. 4", holds := fun s => justified.Holds s.neglect }

/-- Čl. 217 st. 2 takes the graver outcomes from st. 1. -/
def graver : Exception Case := { source := kzSource "čl. 217 st. 2", holds := fun s => s.graverOutcome = true }

/-- Čl. 219 st. 1 and 2, quoted above, as what the court may impose. -/
def maintenanceMay : Norm Case Punishment :=
  { source := kzSource "čl. 219 st. 1, 2"
    scope := Unpaid
    exceptions := [excused]
    deontic := .permission band219 }

/-- Čl. 217 st. 1, quoted above. The court must stay within three months to three years; with mitigation the floor is 30 days. -/
def family217 : Norm Case Punishment :=
  { source := kzSource "čl. 217 st. 1"
    scope := Abandons
    exceptions := [graver]
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 1 else 3) 36 p }

/-- Witness: a parent with a good income has paid nothing for half a year of the maintenance a judgment laid down for their child of five, who is without food and heating. -/
def witness : Case :=
  { neglect := { months := 6, hadMeans := true, providedByOthers := false }, breaksFamilyDuty := true, familyMember := true, helpless := true,
    unpaidMaintenance := true, fixedByDecision := true, graverOutcome := false, mitigated := false }

/-- The same with an adult student who can take care of themselves: čl. 219 only. -/
def student : Case := { witness with helpless := false }

/-- The same without any decision or settlement: čl. 217 only. -/
def noDecision : Case := { witness with fixedByDecision := false }

theorem abandons_of {s : Case} (h : Determined [gross, hardPosition] s.neglect) (h1 : s.breaksFamilyDuty = true) (h2 : s.familyMember = true)
    (h3 : s.helpless = true) : Abandons s :=
  ⟨h1, h2, h3, h _ (List.mem_cons_self ..), h _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))⟩

theorem applies_of {n : Norm Case Punishment} {e : Exception Case} {s : Case} (he : n.exceptions = [e]) (h : n.scope s) (hn : ¬ e.holds s) :
    n.applies s := by
  refine ⟨h, ?_⟩
  rw [he]
  intro e' hm hh
  cases List.mem_singleton.1 hm
  exact hn hh

/-- The witness in words: a parent who has the means leaves the maintenance fixed by a judgment unpaid for six months, and their child of five has neither food nor heating. The
duty was fixed by an enforceable decision and not met (čl. 219 st. 1); if the court finds the breach gross and the child's position hard, a member of the family unable to take
care of themselves was left in it (čl. 217 st. 1). One month of prison is allowed by čl. 219, whether or not the consequences are grave, and below the floor of čl. 217. -/
theorem conflict (h : Determined [gross, hardPosition] witness.neglect) (hj : ¬ justified.Holds witness.neglect) :
    GenuineConflict maintenanceMay family217 :=
  ⟨witness,
    ⟨applies_of rfl ⟨rfl, rfl⟩ hj, applies_of rfl (abandons_of h rfl rfl rfl) (fun hg => Bool.noConfusion hg),
      .prison 1, ⟨fun _ => ⟨by decide, by decide⟩, fun _ => ⟨by decide, by decide⟩⟩, fun hd => absurd hd.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := student) ⟨rfl, rfl⟩ (fun ha => Bool.noConfusion ha.2.2.1))
      (not_moreSpecific_of (t := noDecision) (abandons_of h rfl rfl rfl) (fun hu => Bool.noConfusion hu.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## With health gravely impaired -/

/-- Čl. 219 st. 1 and 2 as the bands the court must keep. -/
def maintenanceMust : Norm Case Punishment := { maintenanceMay with deontic := .duty band219 }

/-- Čl. 217 st. 2, quoted above: one to eight years. -/
def family217Graver : Norm Case Punishment :=
  { source := kzSource "čl. 217 st. 2"
    scope := fun s => Abandons s ∧ s.graverOutcome = true
    deontic := .permission fun _ p => prisonFromTo 12 96 p }

/-- The child of the witness falls gravely ill from it: five years are allowed by čl. 217 st. 2 and above both ceilings of čl. 219, with or without mitigation. -/
theorem conflict_graver (h : Determined [gross, hardPosition] witness.neglect) (hj : ¬ justified.Holds witness.neglect) :
    GenuineConflict family217Graver maintenanceMust := by
  refine ⟨{ witness with graverOutcome := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨abandons_of h rfl rfl rfl, rfl⟩, applies_of rfl ⟨rfl, rfl⟩ hj,
      .prison 60, ⟨by decide, by decide⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { noDecision with graverOutcome := true }) ⟨abandons_of h rfl rfl rfl, rfl⟩ (fun hu => Bool.noConfusion hu.2))
      (not_moreSpecific_of (t := student) ⟨rfl, rfl⟩ (fun ha => Bool.noConfusion ha.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro hd
  by_cases hc : graveConsequences.Holds witness.neglect
  · exact absurd (hd.1 hc).2 (by decide)
  · exact absurd (hd.2 hc).2 (by decide)

/-! ## The readings not taken -/

/-- Čl. 217 if čl. 219 were the rule for all maintenance fixed by a decision. -/
def family217IfSpecial : Norm Case Punishment :=
  { family217 with exceptions := [graver, { source := kzSource "čl. 219", holds := Unpaid }] }

/-- Then nothing collides. -/
theorem no_collision_if_maintenance_special (s : Case) : ¬ Collide maintenanceMay family217IfSpecial s :=
  fun h => h.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h.1.1

/-- Čl. 217 st. 1 compared only in its cases of maintenance fixed by a decision. -/
def family217InPart : Norm Case Punishment :=
  { family217 with scope := fun s => Abandons s ∧ Unpaid s }

/-- Then čl. 217 is the narrower rule and prevails. -/
theorem settled_if_compared_in_part : Settled family217InPart maintenanceMay :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, student, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 219. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The bands of čl. 219, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := maintenanceMay.source
    scope := maintenanceMay.scope
    exceptions := maintenanceMay.exceptions
    deontic := .permission fun s f => f.first = true ∧ band219 s f.punishment }

/-- The band of čl. 217 st. 1, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := family217.source
    scope := family217.scope
    exceptions := family217.exceptions
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 1 else 3) 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3666
