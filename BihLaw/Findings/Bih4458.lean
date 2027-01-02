import BihLaw.Defeasible

/-!
# BIH-4458: who finds the degree of damage of a civilian victim of war, Županija Zapadnohercegovačka

Formalized in MH-3789.

* "SZ": Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom of the canton, čl. 150: 'Tjelesno oštećenje invalida, pravo na
  dodatak za njegu i pomoć druge osobe, kao i nesposobnost za privređivanje, utvrđuje se na temelju nalaza i mišljenja komisije nadležne za pregled invalida
  u postupku i na način koji propiše Ministarstvo.' Čl. 153: in the review the Ministry 'je dužno pribaviti nalaz i mišljenje drugostupanjske liječničke
  komisije'. 'Ministarstvo' is the cantonal one (čl. 9).
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine čl. 21: 'Oštećenje organizma civilne žrtve rata, pravo na dodatak za njegu i
  pomoć od druge osobe, pravo na ortopedski dodatak, kao i nesposobnost za privređivanje, utvrđuju se na osnovu nalaza i mišljenja nadležne institucije iz
  područja medicine i medicinskog vještačenja, određene propisom federalnog ministra rada i socijalne politike'. Čl. 58: applied from 1. 1. 2024.
* The federal minister's rulebook (Službene novine Federacije BiH 27/24, in force 13. 4. 2024, with 53/24) čl. 2: the finding 'o procentu oštećenja organizma
  … donosi Institut za medicinsko vještačenje zdravstvenog stanja'; čl. 3, 4: in both instances.

**What rests on what.** The duty is that of FZ čl. 21: the damage is established on the finding of *the institution the minister has named*. Whom he has named
is a fact of the situation (`named`), not a norm of this proof. **The amendment 7/25 of the rulebook (31. 1. 2025) could not be found**, so whom he names
since then is not known. The witness is therefore a decision of September 2024, when the text of 27/24 with 53/24 was the whole rulebook. For later decisions
the conflict stays exactly as long as the named body is not the canton's commission (`conflict_whenever_another_body_is_named`,
`no_collision_if_commission_named`).

**The commission is not the Institut.** SZ čl. 150 names no body, but speaks of a commission that works in a procedure the cantonal Ministry prescribes, and
čl. 153 of a second-instance one. The Institut is a federal institution, named by the federal minister, working by federal rules (27/24 čl. 5). No cantonal
rule on the commission was found in the corpus. If the Institut's own doctors were the commission, nothing would collide: the same control.

**Two findings.** The centre could ask both bodies, and asking both breaks neither law. The laws collide where the findings differ: one damage is
'utvrđeno na temelju' one or the other. That a percentage is established *on the basis of* a finding when it is the finding's percentage is read from both
articles; neither leaves the centre a percentage of its own. With equal findings both laws can be honoured (`both_honoured_if_findings_agree`), so the
theorem is narrower than 'each law names another body'.

**The reading taken**: the rights SZ regulates under the names the federal law uses are the rights of civilian victims both laws mean. For it: SZ čl. 1
regulates 'prava civilnih žrtava rata i članova njihovih obitelji'; the allowances have the same names and grounds (SZ čl. 135, FZ čl. 11 st. 1), the
municipal centre decides on them (SZ čl. 148, FZ čl. 12 st. 6, 38), and each law keeps one person from drawing the same right twice (SZ čl. 8 st. 1, FZ čl. 6
st. 1). FZ čl. 4 lets a canton widen the rights, not narrow them. Against it: SZ čl. 136 to 142 set amounts and a base of their own, and FZ čl. 11 st. 2 says
that its rights 'ostvaruju se po ovom zakonu'; so SZ may speak only of rights the canton gives of its own. No clause excludes that: it is the control
`no_collision_if_only_cantonal_rights`.

**Priority.** Two legal orders and no clause by which one yields ('ovim Zakonom' in SZ is SZ). FZ čl. 56 told the cantons to align their rules within six
months; it says which law was to follow, not that SZ gives way.
-/

namespace BihLaw.Findings.Bih4458

/-- A body that gives findings on damage of the body. -/
inductive Body where
  /-- the commission for the examination of invalids of SZ čl. 150 -/
  | commission
  /-- Institut za medicinsko vještačenje zdravstvenog stanja -/
  | institute
  deriving DecidableEq, Repr

/-- A request on which the centre for social work establishes the damage. -/
structure Case where
  /-- day of the decision, `YYYYMMDD` -/
  decided : Nat
  /-- a civilian victim of war asks for a right on the ground of damage of the body -/
  claimsOnDamage : Bool
  /-- the centre that decides is in the canton -/
  inCanton : Bool
  /-- the right claimed is one under FZ, not one the canton gives of its own -/
  underFederalLaw : Bool
  /-- the institution the federal minister's rulebook names on that day -/
  named : Body
  /-- the percentage each body finds when it examines the victim -/
  finding : Body → Nat

/-- What the centre does. -/
structure Act where
  /-- it has the finding of this body -/
  obtained : Body → Bool
  /-- the percentage it establishes -/
  established : Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- SZ čl. 150 (quoted above), for a right the article reaches (`reach`). Conditions: the damage of a civilian victim is to be established by a centre in the
canton. Compliant: on the finding of the commission. -/
def onCommissionFor (reach : Case → Prop) : Norm Case Act :=
  { source := cantonal "čl. 150, 153"
    scope := fun c => c.claimsOnDamage = true ∧ c.inCanton = true ∧ reach c
    deontic := .duty fun c a => a.obtained .commission = true ∧ a.established = c.finding .commission }

/-- The reading taken: the article reaches every civilian victim's claim. -/
def onCommission : Norm Case Act := onCommissionFor fun _ => True

/-- FZ čl. 21 with čl. 58 (quoted above). Conditions: the damage of a civilian victim is to be established for a right under FZ, since the law is applied.
Compliant: on the finding of the institution the federal minister has named. -/
def onNamedInstitution : Norm Case Act :=
  { source := federal "čl. 21"
    enacted := 20230817
    scope := fun c => c.claimsOnDamage = true ∧ c.underFederalLaw = true ∧ 20240101 ≤ c.decided
    deontic := .duty fun c a => a.obtained c.named = true ∧ a.established = c.finding c.named }

/-- A request of January 2024 in Grude, decided on 20 September 2024: the rulebook 27/24 with 53/24 names the Institut. The Institut finds 60 %, the
commission 50 %; the first gives the personal disability allowance of FZ čl. 18, the second does not. -/
def witness : Case :=
  { decided := 20240920, claimsOnDamage := true, inCanton := true, underFederalLaw := true, named := .institute
    finding := fun b => match b with
      | .commission => 50
      | .institute => 60 }

/-- One percentage cannot rest on both findings. -/
theorem conflict : GenuineConflict onCommission onNamedInstitution :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 20240101 ≤ 20240920)⟩,
      fun _ ⟨⟨_, h1⟩, _, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On any day, also after the amendment 7/25: the laws collide in every case under both where the named body finds another percentage than the commission. -/
theorem conflict_whenever_another_body_is_named (c : Case) (ha : onCommission.applies c) (hb : onNamedInstitution.applies c)
    (h : c.finding .commission ≠ c.finding c.named) : GenuineConflictAt onCommission onNamedInstitution c :=
  ⟨⟨ha, hb, fun _ ⟨⟨_, h1⟩, _, h2⟩ => h (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if the federal minister named the canton's commission (or the commission were the named institution), nothing would collide. -/
theorem no_collision_if_commission_named (c : Case) (h : c.named = .commission) : ¬ Collide onCommission onNamedInstitution c :=
  fun ⟨_, _, hc⟩ => hc ⟨fun _ => true, c.finding .commission⟩ ⟨⟨rfl, rfl⟩, rfl, by rw [h]⟩

/-- Control: a centre that has both findings honours both laws when they agree. -/
theorem both_honoured_if_findings_agree (c : Case) (h : c.finding .commission = c.finding c.named) :
    ¬ Collide onCommission onNamedInstitution c :=
  fun ⟨_, _, hc⟩ => hc ⟨fun _ => true, c.finding .commission⟩ ⟨⟨rfl, rfl⟩, rfl, h⟩

/-- Control: if čl. 150 reached only rights the canton gives of its own, no claim would fall under both articles. -/
theorem no_collision_if_only_cantonal_rights (c : Case) :
    ¬ Collide (onCommissionFor fun c => c.underFederalLaw = false) onNamedInstitution c :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.2.symm.trans hb.1.2.1)

end BihLaw.Findings.Bih4458
