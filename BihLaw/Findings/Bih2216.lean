import BihLaw.Findings.Bih1792

/-!
# BIH-2216: the licence of a secondary school teacher convicted of a listed offence is taken away whatever the sanction (USK Zakon o srednjem obrazovanju čl. 122 st. 1 tač. a) vs no legal consequence can follow a fine, a suspended sentence or a court admonition (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c)

Formalized in MH-1600. The sanctions and the deletion of a conviction are those of BIH-1792 (`BihLaw/Findings/Bih1792.lean`); the conflict is of another kind,
a duty against a duty, and does not depend on how long a bar lasts.

**The federal law** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with its amendments to 58/25 (applied in `corpus/`), in force 1. 8. 2003.
* čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena ili uvjetna osuda ili
  kad je učinitelj oslobođen kazne.'
* čl. 118 st. 1: 'Pravne posljedice osude koje se odnose na prestanak ili gubitak određenih prava jesu: … c) oduzimanje dozvola ili odobrenja koja se izdaju
  odlukom organa vlasti ili statusa koji se priznaje odlukom organa vlasti'.
* čl. 14 st. 2: the general part applies to children over 14 and younger adults 'osim ako posebnim zakonom nije drukčije propisano'.

**The cantonal law.** Zakon o srednjem obrazovanju, Službeni glasnik Unsko-sanskog kantona 29/25 (22. 12. 2025), in force on 1. 1. 2026 (čl. 198).
* čl. 122 st. 1: 'Licenca se oduzima nastavniku, vaspitaču i stručnom saradniku: a) koji je pravnosnažnom presudom osuđen za krivično djelo: nasilja u
  porodici, oduzimanje maloljetnog lica, zapuštanje i zlostavljanje maloljetnog lica ili rodoskrnavljenje, primanja ili davanja mita, protiv spolne slobode,
  čovječnosti i drugih dobara zaštićenih međunarodnim pravom, bez obzira na izrečenu krivičnu sankciju, b) kome je prestao radni odnos uslijed težih povreda
  iz radnog odnosa utvrđenih ovim propisom.' St. 2: 'Rješenje ministra o oduzimanju licence je konačno.'
* čl. 119 st. 1, 2: 'Licenca je javna isprava. Ministarstvo izdaje licencu …'; čl. 120 st. 1: it is valid for five years.

**The common questions, judged for this provision.**
1. *A legal consequence? Yes*, more plainly than in BIH-1792: a licence issued by a ministry is a 'dozvola' issued by a body of authority, and its taking away
   because of the conviction is the very measure KZ čl. 118 st. 1 tač. c names. No body weighs the teacher's fitness: 'oduzima se'. If it were no legal
   consequence, čl. 117 st. 2 would not speak to it (`no_conflict_if_not_consequence`).
2. *Deletion*: the duty to take the licence away is modelled only while the conviction is not deleted (čl. 125 st. 7), in favour of no conflict.
3. *Cantonal laws*: as in BIH-1792, čl. 117 st. 3 addresses whatever law lays a consequence down. On the other reading nothing collides
   (`no_conflict_if_not_addressed`).

Modelling choices.
* Conduct: whether the minister takes the licence away on the ground of the conviction (`onConviction`) or on another ground (`onOtherGround`: tač. b, a
  security measure). KZ forbids only the first, the canton orders exactly that; taking the licence on another ground does not break KZ čl. 117 st. 2
  and is not at issue.
* 'bez obzira na izrečenu krivičnu sankciju' says which sanctions the duty covers: every one of KZ čl. 6 that a judgment of conviction imposes (fine,
  suspended sentence, court admonition, prison). It does not speak of the KZ, so it is no `overrides` clause. A remitted punishment, where nothing is imposed,
  is left out, in favour of no conflict.
* KZ čl. 14 st. 2 is an exception of the federal norm.
* After prison KZ allows the measure and nothing collides (`no_collision_after_prison`).

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2216

open BihLaw Bih1792

/-- The offences of čl. 122 st. 1 tač. a, and every other one. -/
inductive Offence where
  /-- 'nasilja u porodici'. -/
  | domesticViolence
  /-- 'oduzimanje maloljetnog lica'. -/
  | takingMinor
  /-- 'zapuštanje i zlostavljanje maloljetnog lica'. -/
  | neglectOrAbuseOfMinor
  /-- 'rodoskrnavljenje'. -/
  | incest
  /-- 'primanja ili davanja mita'. -/
  | bribery
  /-- 'protiv spolne slobode'. -/
  | sexualFreedom
  /-- 'čovječnosti i drugih dobara zaštićenih međunarodnim pravom'. -/
  | humanity
  | other
  deriving Repr, DecidableEq

/-- A person convicted by a final judgment who holds a licence. -/
structure Holder where
  /-- Teacher, educator or professional associate of a secondary school, with a licence in force. -/
  licensed : Bool
  offence : Offence
  /-- The conviction: the sanction and what decides on its deletion (KZ čl. 125). The fields of `Case` about a post sought play no part. -/
  conviction : Case
  /-- A child over 14 or a younger adult for whom a special law provides otherwise (KZ čl. 14 st. 2). -/
  specialLawForYoung : Bool
  deriving Repr

/-- What the minister does with the licence. -/
structure Measure where
  /-- Taken away because of the conviction. -/
  onConviction : Bool
  /-- Taken away on another ground. -/
  onOtherGround : Bool
  deriving Repr, DecidableEq

/-- KZ čl. 14 st. 2: 'osim ako posebnim zakonom nije drukčije propisano'. -/
def young : Exception Holder :=
  { source := federalSource "čl. 14 st. 2", holds := fun h => h.specialLawForYoung = true }

/-- KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c (quoted above), under a reading of the common questions. Conditions: a fine, a court admonition, a suspended
sentence or a remitted punishment; a licence. Exception: čl. 14 st. 2. Compliant: the licence is not taken away because of the conviction. -/
def federalUnder (r : Reading) : Norm Holder Measure :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun h => r.addressesCantons = true ∧ r.isConsequence = true ∧ h.conviction.sanction.NoConsequence ∧ h.licensed = true
    exceptions := [young]
    deontic := .duty fun _ m => m.onConviction = false }

def federal : Norm Holder Measure := federalUnder taken

/-- 'bez obzira na izrečenu krivičnu sankciju': every sanction imposed; not a remitted punishment. -/
def AnySanctionImposed (s : Sanction) : Prop := s ≠ .remitted

/-- USK čl. 122 st. 1 tač. a (quoted above). Conditions: teacher, educator or professional associate with a licence; convicted by a final judgment of a listed
offence; any sanction imposed; the conviction not deleted. Compliant: the licence is taken away because of the conviction. -/
def cantonal : Norm Holder Measure :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
                gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article := "čl. 122 st. 1 tač. a" }
    enacted := 20260101
    scope := fun h => h.licensed = true ∧ h.offence ≠ .other ∧ AnySanctionImposed h.conviction.sanction ∧ ¬ h.conviction.Deleted
    deontic := .duty fun _ m => m.onConviction = true }

/-- Every licence holder convicted of a listed offence with a fine, a suspended sentence or an admonition, not deleted and not under a special law for the
young, is a case of the conflict. -/
theorem genuineAt (h : Holder) (hl : h.licensed = true) (ho : h.offence ≠ .other) (hs : h.conviction.sanction.NoConsequence)
    (hr : h.conviction.sanction ≠ .remitted) (hd : ¬ h.conviction.Deleted) (hy : h.specialLawForYoung = false) :
    GenuineConflictAt federal cantonal h := by
  refine ⟨⟨⟨⟨rfl, rfl, hs, hl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hl, ho, hr, hd⟩, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ .canton "Unsko-sanski"; exact Jurisdiction.noConfusion) id id⟩
  · intro e he
    simp only [federal, federalUnder, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h' => Bool.false_ne_true (hy.symm.trans h')
  · intro m hm
    have h1 : m.onConviction = false := hm.1
    have h2 : m.onConviction = true := hm.2
    exact Bool.false_ne_true (h1.symm.trans h2)

/-- A teacher given a suspended sentence, the probation still running. -/
def onProbation (o : Offence) : Holder :=
  { licensed := true, offence := o, specialLawForYoung := false
    conviction := { post := .licenceHeld, sanction := .suspended, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
                    consequenceEndedByCourt := false, securityMeasure := false, eligible := true } }

/-- The witness in words: an adult teacher with a licence is given a suspended sentence for giving a bribe (KZ čl. 381 st. 1, 'od šest mjeseci do pet godina',
so a suspended sentence is open under čl. 62). Čl. 122 st. 1 tač. a orders the minister to take the licence away because of the conviction, whatever the
sanction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c lets no such consequence follow a suspended sentence. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨onProbation .bribery, genuineAt _ rfl (by decide) trivial (by decide) (fun ⟨_, _, ht, _⟩ => Option.noConfusion ht) rfl⟩

/-- After prison KZ čl. 117 st. 2 does not speak and nothing collides. -/
theorem no_collision_after_prison {h : Holder} (hp : h.conviction.sanction.IsPrison) : ¬ Collide federal cantonal h := by
  rintro ⟨hf, _⟩
  have h1 : h.conviction.sanction.NoConsequence := hf.1.2.2.1
  cases hs : h.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- If the taking away were no legal consequence of the conviction, nothing would collide. -/
theorem no_conflict_if_not_consequence (b : Bool) : ¬ GenuineConflict (federalUnder ⟨false, b⟩) cantonal :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- If the general part did not address cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) : ¬ GenuineConflict (federalUnder ⟨b, false⟩) cantonal :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

end BihLaw.Findings.Bih2216
