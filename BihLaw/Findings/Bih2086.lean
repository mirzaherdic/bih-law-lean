import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2086: money from the building-land fees in Srednjobosanski kanton: may be spent also on environmental protection (Zakon o prostornom uređenju čl. 92 st. 5) vs is used for compensation of former owners, developing the land and planning documents (FBiH Zakon o građevinskom zemljištu čl. 63 st. 3)

Formalized in MH-1494, one of three cantons with the same pattern (BIH-2085, 2086, 2087).

Zakon o prostornom uređenju (Službene novine Srednjobosanskog kantona 11/14, 1/25):
* čl. 92 st. 1: 'Uređenje građevinskog zemljišta finansira se iz općinskoga budžeta, sredstvima ostvarenim iz naknade troškova za uređenje građevinskog zemljišta i iz naknade za korištenje građevinskog zemljišta (rente) i naknade za pogodnost građevinskog zemljišta, u skladu s važećim Zakonom o građevinskom zemljištu Federacije Bosne i Hercegovine, te iz drugih sredstava.'
* čl. 92 st. 5: 'Sredstva prikupljena na osnovu naknada iz stava (1) ovoga člana namjenska su i mogu se koristiti isključivo za izradu planske dokumentacije, uređenje građevinskog zemljišta, zaštitu okoliša i drugo.'

FBiH Zakon o građevinskom zemljištu (ZGZ; Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)), čl. 63 st. 3: 'Sredstva koja se ostvaruju iz naknade za
dodijeljeno gradsko građevinsko zemljište na korištenje, naknade za uređenje gradskog građevinskog zemljišta, koriste se za troškove naknade
ranijim vlasnicima, za troškove uređenja zemljišta i troškove izrade prostorno-planske dokumentacije.'

**Is the federal list closed?** (`List`) The paragraph has no 'samo'. It is read as closed (`.closed`), on these grounds:
* it is worded as a rule on what the money is used for, names three costs and has no 'naročito' or 'i drugo';
* FBiH Zakon o budžetima (Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26) čl. 47 st. 1: 'Namjenski prihodi su javni prihodi koji su
  utvrđeni u skladu s posebnim zakonima i čije je korištenje i namjena utvrđeno tim zakonima'. The ZGZ is such a law and čl. 63 st. 3 sets the use;
  čl. 65 st. 1 of the budget law has a payment made 'nezakonito i/ili nenamjenski' returned. The law covers the budgets of municipalities (čl. 1);
* the fee for development covers the actual costs of preparing and equipping the land (ZGZ čl. 70 st. 1).
If the list only names the main uses (`.mainUses`), it forbids nothing and nothing collides (`no_collision_if_main_uses`).

**Conduct**: the purpose a payment from the fee money serves. `environment` is an environmental project that is not part of developing building land;
measures that are part of it (drainage, green areas) are `development` under both laws. The open end of the list ('i drugo', 'i dr.') is encoded as any other purpose; the theorem does not need it.

**Priority.** Two legal orders; neither text gives way to the other on the use of the money.
-/

namespace BihLaw.Findings.Bih2086

open BihLaw

/-- Money of which a municipality in Srednjobosanski kanton disposes, collected for town building land
in an urban area (the cantonal chapter covers only 'urbana područja', čl. 86 st. 1). -/
inductive Money where
  /-- 'naknada za uređenje gradskog građevinskog zemljišta' -/
  | developmentFee
  /-- 'naknada za dodijeljeno gradsko građevinsko zemljište na korištenje' -/
  | allotmentFee
  /-- anything else in the budget -/
  | other
  deriving Repr, DecidableEq

/-- What a payment is for. -/
inductive Purpose where
  | formerOwners
  | development
  | planningDocuments
  /-- environmental protection that is not part of developing building land -/
  | environment
  | other
  deriving Repr, DecidableEq

/-- How the list of ZGZ čl. 63 st. 3 is read. -/
inductive List63 where
  | closed
  | mainUses
  deriving Repr, DecidableEq

/-- Čl. 92 st. 5 with st. 1 (quoted above). Condition encoded: money of the fee for development, one
of the fees of st. 1. The other fees of st. 1 are left out, which only narrows the norm. Allowed: planning documents, development, environmental protection and other purposes. -/
def cantonalUse : Norm Money Purpose :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prostornom uređenju",
                 gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article := "čl. 92 st. 5" }
    scope := fun m => m = .developmentFee
    deontic := .permission fun _ p => p = .planningDocuments ∨ p = .development ∨ p = .environment ∨ p = .other }

/-- ZGZ čl. 63 st. 3 (quoted above). Condition encoded: money of the fee for development or for allotted land. Compliant on the closed reading: one of
the three costs. -/
def federalUse (l : List63) : Norm Money Purpose :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
                 gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article := "čl. 63 st. 3" }
    scope := fun m => m = .developmentFee ∨ m = .allotmentFee
    deontic := .duty fun _ p => l = .closed → p = .formerOwners ∨ p = .development ∨ p = .planningDocuments }

/-- The witness in words: a municipality has collected the fee for the development of town building land and pays from it for an environmental project
that develops no building land. The canton allows it; the federal law has the money used for three other costs. -/
theorem conflict : GenuineConflict cantonalUse (federalUse .closed) := by
  refine ⟨.developmentFee, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .environment, ?_, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · simp [cantonalUse]
  · intro h
    rcases h rfl with h | h | h <;> cases h

/-- Control, the reading not taken: a list of main uses forbids nothing. -/
theorem no_collision_if_main_uses (m : Money) : ¬ Collide cantonalUse (federalUse .mainUses) m := by
  rintro ⟨_, _, p, _, h⟩
  exact h (fun h => List63.noConfusion h)

/-- Control: the purposes both laws name collide with nothing. -/
theorem shared_purposes (l : List63) (m : Money) (p : Purpose) (h : p = .planningDocuments ∨ p = .development) :
    ∀ f, (federalUse l).deontic = .duty f → f m p := by
  intro f hf
  cases hf
  intro _
  rcases h with h | h
  · exact Or.inr (Or.inr h)
  · exact Or.inr (Or.inl h)

end BihLaw.Findings.Bih2086
