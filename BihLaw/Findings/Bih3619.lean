import BihLaw.Defeasible

/-!
# BIH-3619 (rejected): keeping or selling the pledge at a price an expert set in advance (RS Zakon o obligacionim odnosima čl. 973 vs Zakon o stvarnim pravima čl. 147 st. 4)

Formalized in MH-2443 from the corpus text of the Zakon o obligacionim odnosima (ekavian, from a Serbian Government body, not a gazette page) and of
the Zakon o stvarnim pravima (Službeni glasnik Republike Srpske 124/08 with its later changes; none touched čl. 147).

Modelling choices.
* **The conditions cross.** Čl. 973 st. 1 voids a price fixed in advance however it was found, for a movable and, through čl. 996, for a pledged right.
  Čl. 147 st. 4 lets the clause stand only if the price is prescribed or rests on an expert's appraisal, for every pledge, a mortgage as well. The
  appraisal is written as a condition ('осим ако … ако је одређена на основу процјене вјештака'), so it belongs in `scope`. Neither norm is narrower,
  and the later law of the same legal order and rank prevails (`settled`).
* **The same by subject.** Čl. 147 st. 1 lists the ways of pledging, and its first one, handing over a movable, is the contract of čl. 966. Compared for
  that way alone, whole rule against whole rule, the scopes are equal and the later law prevails again (`settled_for_handed_over_pledges`).
* **'Осим ако' as a mere exemption**: if čl. 147 st. 4 only takes the clause out of its own nullity and permits nothing, two bans meet and nothing
  collides (`no_collision_if_only_exempt`).
* **The clause of čl. 344 st. 1** ('ако посебним законом није друкчије одређено'): if it keeps čl. 973 as a special law, čl. 147 st. 4 gives way and
  nothing collides (`no_collision_if_reserved`).
* **The reading not taken**: čl. 147 st. 4 as one rule for every pledge, with the appraisal as part of what it orders, and čl. 344 st. 1 not reaching
  čl. 973. Then the special rule is the earlier one and the conflict is genuine (`genuine_if_one_rule_for_all_pledges`).
-/

namespace BihLaw.Findings.Bih3619

open BihLaw

/-- What is pledged, and how (Zakon o stvarnim pravima čl. 147 st. 1). -/
inductive Pledge where
  /-- 'предати повјериоцу одређену покретну ствар у залог'; Zakon o obligacionim odnosima čl. 966, 968. -/
  | movableHandedOver
  /-- 'пренијети неко право ради осигурања'; Zakon o obligacionim odnosima čl. 989 to 996. -/
  | right
  /-- 'допустити да своје заложно право упише у јавни регистар', as a mortgage. -/
  | registered
  deriving DecidableEq, Repr

/-- How the price fixed in advance was found. -/
inductive Price where
  /-- 'cena propisana', 'прописану цијену'. -/
  | prescribed
  /-- 'одређена на основу процјене вјештака'. -/
  | expert
  /-- Any other price the parties agreed. -/
  | agreed
  deriving DecidableEq, Repr

/-- A clause of a contract of pledge that lets the creditor, once the claim is due and unpaid, sell the pledge or keep it at a price fixed in advance. -/
structure Clause where
  pledge : Pledge
  price : Price
  deriving Repr

/-- What the creditor does when the claim is not paid. -/
inductive Act where
  /-- Sells or keeps the pledge at the price of the clause. -/
  | useClause
  /-- Leaves the clause aside, as if it were not written. -/
  | leaveClause
  deriving DecidableEq, Repr

/-- Čl. 973 st. 2: 'Ali, ako je u zalogu data stvar čija je cena propisana, ugovarači se mogu sporazumeti da će poverilac moći prodati založenu stvar po
propisanoj ceni ili je po toj zadržati za sebe.' -/
def prescribedPrice : Exception Clause :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o obligacionim odnosima"
                gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni glasnik Republike Srpske 17/93, 3/96, 39/03, 74/04"
                article := "čl. 973 st. 2" }
    holds := fun s => s.price = .prescribed }

/-- Čl. 973 st. 1: 'Ništava je odredba ugovora o zalozi … kao i odredba da će u tom slučaju poverilac moći po unapred određenoj ceni prodati založenu
stvar ili je zadržati za sebe.' A contract of pledge concerns a movable handed over (čl. 966, 968); čl. 996 extends the rules to claims and other rights.
In force 1. 10. 1978 (čl. 1109). -/
def void : Norm Clause Act :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o obligacionim odnosima"
                gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni glasnik Republike Srpske 17/93, 3/96, 39/03, 74/04"
                article := "čl. 973 st. 1" }
    enacted := 19781001
    scope := fun s => s.pledge = .movableHandedOver ∨ s.pledge = .right
    exceptions := [prescribedPrice]
    deontic := .duty fun _ a => a ≠ .useClause }

/-- Čl. 147 st. 4: 'Ништавне су и одредбе уговора да повјерилац може по својој вољи или по унапријед одређеној цијени отуђити залог или га задржати за
себе, осим ако залог има прописану цијену или ако је одређена на основу процјене вјештака.' Read as a permission of the clause in the two cases it
names, for every pledge of st. 1. In force 4. 1. 2009 (čl. 357: the eighth day after 27. 12. 2008). -/
def valid : Norm Clause Act :=
  { source := { jurisdiction := .rs, rank := .law, act := "Закон о стварним правима"
                gazette := "Službeni glasnik Republike Srpske 124/08, 3/09, 58/09, 95/11, 60/15, 18/16, 107/19, 1/21, 119/21, 21/26"
                article := "čl. 147 st. 4" }
    enacted := 20090104
    scope := fun s => s.price = .prescribed ∨ s.price = .expert
    deontic := .permission fun _ a => a = .useClause }

/-- A painting handed over as a pledge; the contract lets the creditor keep it at the price an expert set when it was concluded. -/
def painting : Clause := { pledge := .movableHandedOver, price := .expert }

theorem void_painting : void.applies painting := by
  refine ⟨Or.inl rfl, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Price.noConfusion h
  | tail _ h => cases h

/-- The two rules collide on the painting. -/
theorem collide : Collide valid void painting :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), void_painting, .useClause, rfl, fun h => h rfl⟩

/-- The conditions cross: a mortgage with an expert's price; a movable at a price merely agreed. -/
theorem conditions_cross : ¬ MoreSpecific void valid ∧ ¬ MoreSpecific valid void :=
  ⟨not_moreSpecific_of (t := { painting with price := .agreed }) (Or.inl rfl) (fun h => by rcases h with h | h <;> cases h),
    not_moreSpecific_of (t := { painting with pledge := .registered }) (Or.inr rfl) (fun h => by rcases h with h | h <;> cases h)⟩

/-- *Lex posterior*: the clause with the expert's price is valid. -/
theorem settled : Settled valid void := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict valid void :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Other readings -/

/-- Čl. 147 st. 4 as an exemption from its own nullity only: a ban on every other clause, and no permission. -/
def onlyExempt : Norm Clause Act :=
  { valid with
    scope := fun s => s.price = .agreed
    deontic := .duty fun _ a => a ≠ .useClause }

/-- Then a creditor who leaves the clause aside meets both laws, and nothing collides. -/
theorem no_collision_if_only_exempt (s : Clause) : ¬ Collide onlyExempt void s :=
  fun h => h.2.2 .leaveClause ⟨fun e => Act.noConfusion e, fun e => Act.noConfusion e⟩

/-- Čl. 344 st. 1 read to keep čl. 973: 'примјењују се одредбе овог закона, ако посебним законом није друкчије одређено'. -/
def reserved : Exception Clause :=
  { source := { valid.source with article := "čl. 344 st. 1" }, holds := void.scope }

/-- Then čl. 147 st. 4 gives way wherever čl. 973 governs. -/
theorem no_collision_if_reserved (s : Clause) : ¬ Collide { valid with exceptions := [reserved] } void s :=
  fun h => h.1.2 reserved (List.Mem.head _) h.2.1.1

/-- Čl. 147 st. 4 as one rule for the pledges in `P`: the clause may be used if and only if the price is prescribed or an expert's. -/
def oneRule (P : Pledge → Prop) : Norm Clause Act :=
  { valid with
    scope := fun s => P s.pledge
    deontic := .permission fun s a => (s.price = .prescribed ∨ s.price = .expert) ∧ a = .useClause }

/-- Compared for the pledges čl. 973 knows (a movable handed over, a right), the scopes are equal and the later law prevails. -/
theorem settled_for_handed_over_pledges : Settled (oneRule fun p => p = .movableHandedOver ∨ p = .right) void := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact h.2.2.2.elim fun _ ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control, the reading not taken: one rule for every pledge, a mortgage included, and no effect of čl. 344 st. 1. -/
theorem genuine_if_one_rule_for_all_pledges : GenuineConflict void (oneRule fun _ => True) :=
  ⟨painting,
    ⟨void_painting, Norm.applies_of_no_exceptions rfl trivial, .useClause, ⟨Or.inr rfl, rfl⟩, fun h => h rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, { painting with pledge := .registered }, trivial, fun h => by rcases h with h | h <;> cases h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3619
