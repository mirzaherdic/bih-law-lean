import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0112, cross-check (MH-339)

Second formalization, written without reading `BihLaw.Findings.Bih0112` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-bankama-republike-srpske/` (4/17, 19/18, 54/19, 63/24, 45/25, consolidated in
the corpus).

**The texts.**

* Zakon o bankama Republike Srpske čl. 223 st. 1 tač. 3: "Postupak restrukturiranja sprovodi se u
  skladu sa slјedećim načelima: … 3) organi upravlјanja i po potrebi više rukovodstvo banke se
  razrješavaju, osim kada se, zavisno od konkretnih okolnosti, smatra da je potpuno ili djelimično
  zadržavanje organa upravlјanja i višeg rukovodstva neophodno za postizanje cilјeva
  restrukturiranja". The "organi upravlјanja" are the supervisory board and the management board
  (čl. 52 st. 3).
* čl. 74 st. 1 tač. 4: "Agencija oduzima saglasnost za obavlјanje funkcije člana uprave, ako: … 4)
  imenuje privremenog ili posebnog upravnika, ili pokrene postupak likvidacije banke." St. 3: where
  the Agency withdraws a member's consent, the supervisory board must within five days dismiss the
  member and appoint an acting member under čl. 70 st. 8.
* čl. 62 st. 1 tač. 4: the same for members of the supervisory board ("Agencija oduzima saglasnost
  za obavlјanje funkcije člana nadzornog odbora, ako: … 4) Agencija imenuje privremenog ili posebnog
  upravnika"); st. 3: the general meeting then dismisses the member "bez odgađanja".
* čl. 239 st. 1–2: "Agencija uvodi posebnu upravu imenovanjem jednog ili više posebnih upravnika ako
  ocijeni da bi promjena načina upravlјanja i rukovođenja bankom doprinijela ostvarivanju cilјeva
  restrukturiranja", "u bilo kojem trenutku postupka restrukturiranja"; st. 4: "Danom donošenja
  rješenja o uvođenju posebne uprave, sva ovlašćenja uprave, nadzornog odbora i skupštine akcionara
  banke preuzima posebni upravnik"; st. 5 calls the management "prethodni članovi uprave". A special
  administrator exists only in restructuring; a temporary administrator (čl. 210) is a supervisory
  measure outside it.

**The collision.** In a bank in restructuring the Agency appoints a special administrator and
determines that keeping some members of the management board is necessary for the objectives of
restructuring. Čl. 223 st. 1 tač. 3 allows them to be kept; čl. 74 st. 1 tač. 4 obliges the Agency
to withdraw their consent, which ends their function (st. 3). `collide` proves it, on the Agency's
determination of the open term (`retentionNecessary`).

**Priority: settled, not genuine (my reading).** Both provisions answer the same question (do the
members of the bank's organs stay when the bank is restructured) and come from one act, so
*posterior* plays no part; *specialis* decides it. Tač. 4 of čl. 74 st. 1 lists three separate
events (a temporary administrator, a special administrator, liquidation); for the case at hand its
rule is the one for a special administrator, which is appointed only in restructuring (čl. 239
st. 1–2, put in the situation type as `special_in_restructuring`, not in either norm). That rule
(`withdrawSpecial`) is strictly narrower than čl. 223 st. 1 tač. 3, which governs every
restructuring, with or without special administration: so it prevails (`settled`), and the
retention clause of čl. 223 governs restructurings in which the Agency does not appoint a special
administrator. The rest of the law points the same way: special administration takes over "sva
ovlašćenja uprave, nadzornog odbora i skupštine" (čl. 239 st. 4) and is introduced because a change
of management would help the objectives (st. 1); the old management are "prethodni članovi uprave"
(st. 5). An Agency that finds the old organs necessary keeps them by not appointing a special
administrator.

**The other reading.** Taken as one norm with all three events, čl. 74 st. 1 tač. 4 is not narrower
than čl. 223 (a temporary administrator outside restructuring falls under it and not under čl. 223),
nor the reverse, and the framework finds the collision genuine (`genuine_whole`). That reading lets
the temporary-administrator and liquidation cases, which cannot arise in the collision, decide the
priority of the special-administrator case; it is not taken.

The supervisory board (čl. 62 st. 1 tač. 4) is the same (`settled_board`).
-/

namespace BihLaw.Findings.Bih0112CrossCheck

open BihLaw

/-- Which organ the member sits on. -/
inductive Organ where
  | management
  | supervisory
  deriving Repr, DecidableEq

/-- A member of an organ of a bank with its seat in Republika Srpska, at a moment of the Agency's
measures. -/
structure Situation where
  organ : Organ
  /-- the Agency has decided to start restructuring the bank (čl. 231) -/
  restructuring : Bool
  /-- the Agency has appointed a special administrator (čl. 239) -/
  specialAdmin : Bool
  /-- the Agency has appointed a temporary administrator (čl. 210) -/
  temporaryAdmin : Bool
  /-- the Agency has started the bank's liquidation -/
  liquidation : Bool
  /-- čl. 239 st. 1–2: special administration is introduced only in restructuring -/
  special_in_restructuring : specialAdmin = true → restructuring = true

/-- What becomes of the member. -/
structure Conduct where
  /-- the member stays in office: the consent is not withdrawn and the member is not dismissed -/
  keeps : Bool
  deriving Repr, DecidableEq

def zbrs (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

/-- Čl. 223 st. 1 tač. 3. -/
def retentionNecessary : OpenTerm Situation :=
  { term := "smatra da je potpuno ili djelimično zadržavanje organa upravlјanja i višeg rukovodstva neophodno za postizanje cilјeva restrukturiranja",
    source := zbrs "čl. 223 st. 1 tač. 3",
    decidedBy := "the Banking Agency of Republika Srpska, conducting the restructuring",
    why := "'zavisno od konkretnih okolnosti': a judgement on the objectives of čl. 222, with no criteria in the law" }

/-- Čl. 223 st. 1 tač. 3. Conditions: a restructuring procedure ("Postupak restrukturiranja"), a
member of an organ of management (both organs, čl. 52 st. 3). Allowed: keeping the member, where
the Agency considers retention necessary ("osim kada se … smatra da je … zadržavanje … neophodno").
The open term conditions what is allowed, as the principle's exception, so the scope is the
principle's own condition. -/
def retain223 : Norm Situation Conduct :=
  { source := zbrs "čl. 223 st. 1 tač. 3",
    enacted := 20170125,
    scope := fun s => s.restructuring = true,
    deontic := .permission fun s c => retentionNecessary.Holds s ∧ c.keeps = true }

/-- Čl. 74 st. 1 tač. 4 (with st. 3), as one norm. Conditions: a member of the management board;
the Agency appoints a temporary or special administrator, or starts liquidation. Duty: withdraw the
consent ("Agencija oduzima saglasnost"), so that the member is dismissed (st. 3). -/
def withdraw74 : Norm Situation Conduct :=
  { source := zbrs "čl. 74 st. 1 tač. 4",
    enacted := 20170125,
    scope := fun s => s.organ = .management ∧
      (s.temporaryAdmin = true ∨ s.specialAdmin = true ∨ s.liquidation = true),
    deontic := .duty fun _ c => c.keeps = false }

/-- Čl. 74 st. 1 tač. 4, its rule for a special administrator ("imenuje … posebnog upravnika"). -/
def withdrawSpecial : Norm Situation Conduct :=
  { source := zbrs "čl. 74 st. 1 tač. 4",
    enacted := 20170125,
    scope := fun s => s.organ = .management ∧ s.specialAdmin = true,
    deontic := .duty fun _ c => c.keeps = false }

/-- Čl. 62 st. 1 tač. 4, its rule for a special administrator, for the supervisory board. -/
def withdrawBoardSpecial : Norm Situation Conduct :=
  { source := zbrs "čl. 62 st. 1 tač. 4",
    enacted := 20170125,
    scope := fun s => s.organ = .supervisory ∧ s.specialAdmin = true,
    deontic := .duty fun _ c => c.keeps = false }

/-- A management board member of a bank in restructuring under special administration. -/
def witness : Situation :=
  { organ := .management, restructuring := true, specialAdmin := true, temporaryAdmin := false,
    liquidation := false, special_in_restructuring := fun _ => rfl }

/-- A management board member of a bank under temporary administration, not in restructuring. -/
def temporaryOnly : Situation :=
  { organ := .management, restructuring := false, specialAdmin := false, temporaryAdmin := true,
    liquidation := false, special_in_restructuring := fun h => Bool.noConfusion h }

/-- A management board member of a bank in restructuring without special administration. -/
def plainRestructuring : Situation :=
  { organ := .management, restructuring := true, specialAdmin := false, temporaryAdmin := false,
    liquidation := false, special_in_restructuring := fun _ => rfl }

/-- Where the Agency determines retention necessary, keeping the member is allowed by čl. 223 and
forbidden by čl. 74 (either reading of it). -/
theorem collide (h : Determined [retentionNecessary] witness) :
    Collide retain223 withdraw74 witness ∧ Collide retain223 withdrawSpecial witness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl rfl)⟩,
      ⟨true⟩, ⟨h _ (List.Mem.head _), rfl⟩, fun h => Bool.noConfusion h⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨true⟩, ⟨h _ (List.Mem.head _), rfl⟩, fun h => Bool.noConfusion h⟩⟩

/-- The rule for a special administrator is strictly narrower than čl. 223 st. 1 tač. 3. -/
theorem more_specific : MoreSpecific withdrawSpecial retain223 :=
  ⟨fun t ⟨_, hs⟩ => t.special_in_restructuring hs,
    ⟨plainRestructuring, rfl, fun ⟨_, h⟩ => Bool.noConfusion h⟩⟩

/-- *Lex specialis* within one act: the withdrawal on the appointment of a special administrator is
settled over the retention clause of čl. 223. -/
theorem settled : Settled withdrawSpecial retain223 :=
  settled_specialis_within_act rfl rfl rfl more_specific
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So there is no genuine conflict in any situation. -/
theorem not_genuine (s : Situation) : ¬ GenuineConflictAt withdrawSpecial retain223 s :=
  not_genuine_of_settled (Or.inl settled)

/-- The supervisory board likewise (čl. 62 st. 1 tač. 4). -/
theorem settled_board : Settled withdrawBoardSpecial retain223 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t ⟨_, hs⟩ => t.special_in_restructuring hs,
      ⟨{ plainRestructuring with organ := .supervisory }, rfl, fun ⟨_, h⟩ => Bool.noConfusion h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: čl. 74 st. 1 tač. 4 as one norm with its three events. Its conditions and
those of čl. 223 cross, so the framework finds the collision genuine, on the Agency's
determination. -/
theorem genuine_whole (h : Determined [retentionNecessary] witness) :
    GenuineConflictAt retain223 withdraw74 witness :=
  ⟨(collide h).1,
    unsettled_within_act_of_incomparable rfl
      (fun hm => Bool.noConfusion
        ((hm.1 plainRestructuring rfl).2.elim (fun h => h) (fun h => h.elim (fun h => h) (fun h => h)) :
          false = true))
      (not_moreSpecific_of (t := temporaryOnly) ⟨rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0112CrossCheck
