import BihLaw.Defeasible

/-!
# BIH-4357: who finds the degree of damage of a civilian victim of war, Srednjobosanski kanton

Formalized in MH-3774.

* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* SZ čl. 132 st. 1: 'Tjelesno oštećenje invalida, pravo na doplatak za njegu i pomoć drugog lica, pravo na ortopedski doplatak … te nesposobnost za
  privređivanje, utvrđuju se u prvom i drugom stepenu na osnovu nalaza i mišljenja komisije nadležne za pregled vojnih invalida ili civilnih žrtava rata, a u
  postupku i na način prema odgovarajućim propisima za vojne invalide u Federaciji.'
* SZ čl. 168 st. 3: 'Centar za socijalni rad osniva potrebne komisije, prema ovome zakonu, u prvom stepenu, a resorno ministarstvo u drugom stepenu'.
* FZ čl. 21: 'Oštećenje organizma civilne žrtve rata, pravo na dodatak za njegu i pomoć od druge osobe, pravo na ortopedski dodatak, kao i nesposobnost za
  privređivanje, utvrđuju se na osnovu nalaza i mišljenja nadležne institucije iz područja medicine i medicinskog vještačenja, određene propisom federalnog
  ministra rada i socijalne politike'.
* The minister's rulebook (Službene novine Federacije BiH 27/24, in force 13. 4. 2024, with 53/24) čl. 2 to 4: the finding is given by the Institut za
  medicinsko vještačenje zdravstvenog stanja, in both instances.

**Whom the minister named** is a fact of the situation (`named`). The amendment 7/25 of the rulebook (31. 1. 2025) was not found, so the witness is a decision
of September 2024 (`conflict_whenever_named_is_no_commission` holds for any day).

**Two commissions in SZ.** 'Vojnih invalida ili civilnih žrtava rata': the centre may rest on either. The one for civilian victims is founded by the centre
(čl. 168 st. 3). The one for war invalids is that of the FBiH veterans' law: members named by the cantonal body (Zakon o pravima branilaca i članova
njihovih porodica čl. 47 st. 1, 5), which 'može angažirati i specijaliziranu medicinsku ustanovu za vršenje poslova' of it (st. 8), and the Institut works in
that field too (law on the Institut čl. 8). So where the Institut has been engaged for war invalids, and if an institution so engaged is the 'komisija' of
čl. 132, its finding honours both laws: control `no_collision_if_institute_does_war_invalids`. Whether it is engaged in this canton is not known; the witness
is a canton in which it is not. This is the main doubt.

**Two findings.** Both can be obtained. The laws collide where they differ: one damage is established 'na osnovu' one or the other. That the established
percentage is the one in the finding is read from both articles; with equal findings nothing collides (`both_honoured_if_findings_agree`).

**One right, not two (the reading taken).** SZ speaks of the benefits FZ gives. For it: SZ čl. 1 'bliže' regulates 'osnovna prava civilnih žrtava rata', so
rights that exist; the benefits have the same names and grounds (SZ čl. 107, FZ čl. 11 st. 1); the same centre decides (SZ čl. 130, FZ čl. 12 st. 6, 38); FZ
čl. 4 has the cantons secure and widen 'prava utvrđenih ovim zakonom', and čl. 56 has them align their rules. Against it: FZ čl. 11 st. 2 has its benefits
exercised 'po ovom zakonu', and SZ čl. 122 st. 1 gives no right to whoever meets the conditions 'prema nekim drugim propisima'. No clause decides; on the
other reading nothing collides (`no_collision_if_separate`).

**Priority.** Two legal orders and no clause by which one norm yields. FZ čl. 56 says which law was to follow, not that SZ gives way.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced the provision. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4357

/-- A body that gives findings on damage of the body. -/
inductive Body where
  /-- the commission the centre (in the second instance the Ministry) founds, SZ čl. 168 st. 3 -/
  | centresCommission
  /-- the commission of physicians for war invalids, Zakon o pravima branilaca čl. 47 st. 1, 5 -/
  | warInvalidsCommission
  /-- Institut za medicinsko vještačenje zdravstvenog stanja -/
  | institute
  deriving DecidableEq, Repr

/-- A claim on which the centre establishes the damage. -/
structure Case where
  /-- day of the decision, `YYYYMMDD` -/
  decided : Nat
  /-- a civilian victim of war claims a benefit on the ground of damage of the body -/
  claimsOnDamage : Bool
  /-- the deciding centre is in the canton -/
  inCanton : Bool
  /-- the benefit is one of FZ čl. 11 st. 1, not one the canton gives of its own -/
  underFederalLaw : Bool
  /-- the institution the federal minister's rulebook names on that day -/
  named : Body
  /-- the Institut has been engaged for the work of the commission for war invalids (čl. 47 st. 8) -/
  instituteForWarInvalids : Bool
  /-- the percentage each body finds when it examines the victim -/
  finding : Body → Nat

/-- What the centre does. -/
structure Act where
  /-- it has the finding of this body -/
  obtained : Body → Bool
  /-- the percentage it establishes -/
  established : Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- The bodies whose finding SZ čl. 132 st. 1 accepts: a commission for civilian victims or one for war invalids. The Institut counts only where it does the
work of the latter. -/
def commissionOfSZ (c : Case) : Body → Prop
  | .centresCommission => True
  | .warInvalidsCommission => True
  | .institute => c.instituteForWarInvalids = true

/-- SZ čl. 132 st. 1 with 168 st. 3 (quoted above), for the claims it reaches (`reach`). Conditions: the damage of a civilian victim is to be established by a
centre in the canton. Compliant: on the finding of one of the two commissions. -/
def onCommissionFor (reach : Case → Prop) : Norm Case Act :=
  { source := cantonal "čl. 132 st. 1, čl. 168 st. 3"
    scope := fun c => c.claimsOnDamage = true ∧ c.inCanton = true ∧ reach c
    deontic := .duty fun c a => ∃ b, commissionOfSZ c b ∧ a.obtained b = true ∧ a.established = c.finding b }

/-- The reading taken: the article reaches every civilian victim's claim. -/
def onCommission : Norm Case Act := onCommissionFor fun _ => True

/-- FZ čl. 21 with čl. 58 (quoted above). Conditions: the damage is to be established for a benefit under FZ, since the law is applied. Compliant: on the
finding of the institution the federal minister has named. -/
def onNamedInstitution : Norm Case Act :=
  { source := federal "čl. 21"
    enacted := 20230817
    scope := fun c => c.claimsOnDamage = true ∧ c.underFederalLaw = true ∧ 20240101 ≤ c.decided
    deontic := .duty fun c a => a.obtained c.named = true ∧ a.established = c.finding c.named }

/-- On any day: the laws collide in every case under both where the named body finds another percentage than each commission SZ accepts. -/
theorem conflict_whenever_named_is_no_commission (c : Case) (ha : onCommission.applies c) (hb : onNamedInstitution.applies c)
    (h : ∀ b, commissionOfSZ c b → c.finding b ≠ c.finding c.named) : GenuineConflictAt onCommission onNamedInstitution c :=
  ⟨⟨ha, hb, fun _ ⟨⟨b, hc, _, h1⟩, _, h2⟩ => h b hc (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A claim of January 2024 in Travnik (within the time of FZ čl. 20), decided on 20 September 2024; the rulebook names the Institut, which has not been
engaged for war invalids in the canton. It finds 60 %, each commission 50 %: the first gives the personal benefit (FZ čl. 18, SZ čl. 103), the second none. -/
def witness : Case :=
  { decided := 20240920, claimsOnDamage := true, inCanton := true, underFederalLaw := true, named := .institute, instituteForWarInvalids := false
    finding := fun b => match b with
      | .institute => 60
      | _ => 50 }

/-- One percentage cannot rest on a commission's finding of 50 % and on the Institut's of 60 %. -/
theorem conflict : GenuineConflict onCommission onNamedInstitution :=
  ⟨witness, conflict_whenever_named_is_no_commission witness (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 20240101 ≤ 20240920)⟩) (by
      intro b hb
      cases b
      · exact (by decide : (50 : Nat) ≠ 60)
      · exact (by decide : (50 : Nat) ≠ 60)
      · exact Bool.noConfusion (hb : false = true))⟩

/-- Control: if the Institut does the work of the commission for war invalids, its finding honours both laws. -/
theorem no_collision_if_institute_does_war_invalids (c : Case) (hn : c.named = .institute) (h : c.instituteForWarInvalids = true) :
    ¬ Collide onCommission onNamedInstitution c :=
  fun ⟨_, _, hc⟩ => hc ⟨fun _ => true, c.finding .institute⟩ ⟨⟨.institute, h, rfl, rfl⟩, rfl, by rw [hn]⟩

/-- Control: a centre that has both findings honours both laws when they agree. -/
theorem both_honoured_if_findings_agree (c : Case) (b : Body) (hb : commissionOfSZ c b) (h : c.finding b = c.finding c.named) :
    ¬ Collide onCommission onNamedInstitution c :=
  fun ⟨_, _, hc⟩ => hc ⟨fun _ => true, c.finding b⟩ ⟨⟨b, hb, rfl, rfl⟩, rfl, h⟩

/-- Control, the reading not taken: if SZ spoke only of benefits of the canton's own, no claim would fall under both. -/
theorem no_collision_if_separate (c : Case) : ¬ Collide (onCommissionFor fun c => c.underFederalLaw = false) onNamedInstitution c :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.2.symm.trans hb.1.2.1)

end BihLaw.Findings.Bih4357
