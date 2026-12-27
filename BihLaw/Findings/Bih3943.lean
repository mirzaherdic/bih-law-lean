import BihLaw.Defeasible

/-!
# BIH-3943: a detainee of the Court of BiH moved to a detention unit in Republika Srpska: the Court decides by its own ruling (state law on the execution of sanctions čl. 125 st. 1, 2) vs it must first ask for the consent of the RS minister of justice (RS law on the execution of sanctions čl. 243 st. 3)

Formalized in MH-2636.

**The state law** (Službeni glasnik BiH 22/16, official consolidated text).
* Čl. 125 st. 1: 'Ako je u interesu vođenja krivičnog postupka ili ako to zahtijevaju sigurnosni razlozi, pritvorenik se može premjestiti iz jednog u drugi zavod ili na liječenje iz jedne zdravstvene ustanove u drugu zdravstvenu ustanovu bilo kojeg od entiteta.'
* St. 2: 'Rješenje o premještaju pritvorenika iz stava (1) ovog člana donosi Sud ili drugi sud u Bosni i Hercegovini kad je na njega Sud prenio vođenje postupka.'
* Čl. 1 st. 5: detention ordered by the Court of BiH is executed under this law 'čak i kada se izvršava u entitetskom zavodu'.

**The RS law** (63/18, 55/23, 29/26; čl. 243 as replaced by 29/26 čl. 13). Čl. 243 st. 3: 'Sud Bosne i Hercegovine, Osnovni sud i Apelacioni sud Brčko Distrikta Bosne i Hercegovine dužni su, prije donošenja rješenja o određivanju pritvora ili premještaja pritvorenika u
Ustanove, tražiti saglasnost ministra, kojom se određuje pritvorska jedinica u koju se pritvoreno lice može primiti.' 'Ministar' is the RS minister of justice, 'Ustanove' the prisons of Republika Srpska.

**What collides.** A ruling of the Court that moves the detainee without having asked the RS minister: the state law lets the Court make it, the RS law forbids it.

**Readings.**
1. *'Tražiti saglasnost'* is taken as no more than asking before the ruling; that is enough for the conflict. St. 4 says 'donosi se uz saglasnost' where the consent must be there, so the words differ within one article. If the Court must also have the consent, the conflict stays:
  `conflict_if_consent_needed`.
2. *The state law is silent on the consent of others.* If its permission leaves room for conditions of other laws, nothing collides: `no_collision_if_silence_leaves_room`. That is the main objection. Taken: a full rule, because čl. 125 states the grounds, who decides and the appeal, and because the same law
  writes such a consent where it wants one (čl. 214 st. 2, 3, on juveniles: 'po prethodnoj saglasnosti ministrastva pravde tog entiteta'). An inference.
3. *Čl. 243 st. 5 of the RS law* applies the state law 'na izvršenje kazne zatvora i mjere pritvora' ordered by the Court of BiH. If it displaced st. 3, nothing would collide (`no_collision_if_st5_displaces`). Then st. 2 to 4 would be empty for the Court of BiH, which they
  name first. A reference that would empty the rule beside it does not displace it (`docs/method/conflicts.md`, "A law that refers a matter to another law").
4. *Čl. 2 of the RS law* applies it to persons 'koja se nalaze u' its prisons 'ako drugim zakonom nije drugačije propisano'. Čl. 243 st. 3 speaks to courts about persons who are not there yet, and the clause would empty it as well. If it did reach st. 3, the state law would prevail: `settled_if_clause_of_article_2_reaches`.
5. *The criminal procedure law* (čl. 138 st. 1: on a sentence of five years or more 'Sud će odmah odrediti ili produžiti pritvor') gives no conflict of its own: the Court can order detention at once and hold the person elsewhere, and the RS law speaks only of a ruling that places the person in
  Republika Srpska (`detention_at_once_meets_both`). The first placement there under čl. 257 is not claimed: that article holds only 'Sve dok Bosna i Hercegovina ne bude imala zavode predviđene ovim zakonom'.

**Open terms.** The grounds of čl. 125 st. 1 are for the Court to assess; the theorem supposes that reasons of security require the transfer.

**Priority.** Laws of two legal orders: neither *specialis* nor *posterior* reaches across them.
-/

namespace BihLaw.Findings.Bih3943

open BihLaw

/-- A detainee held on a ruling of the Court of BiH, whom the Court considers moving. -/
structure Detainee where
  /-- the institution the person is to be moved to is a prison of Republika Srpska -/
  toRS : Bool
  deriving Repr

/-- What the Court does. -/
structure Act where
  /-- it makes the ruling on the transfer to that institution -/
  ruling : Bool
  /-- it asked the RS minister for consent before the ruling -/
  asked : Bool
  /-- the minister gave the consent before the ruling -/
  consent : Bool
  deriving Repr

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- `Holds`: the interest of the criminal proceedings calls for the transfer. -/
def proceedingsInterest : OpenTerm Detainee :=
  { term := "u interesu vođenja krivičnog postupka", source := stateLaw "čl. 125 st. 1"
    decidedBy := "the Court of BiH", why := "the law gives no criteria" }

/-- `Holds`: reasons of security require the transfer. -/
def securityReasons : OpenTerm Detainee :=
  { term := "ako to zahtijevaju sigurnosni razlozi", source := stateLaw "čl. 125 st. 1"
    decidedBy := "the Court of BiH", why := "the law gives no criteria" }

/-- State law čl. 125 st. 1, 2 (quoted above): one of the two grounds. Allows: the Court's ruling on the transfer, to an institution of either entity. -/
def courtMayMove : Norm Detainee Act :=
  { source := stateLaw "čl. 125 st. 1, 2"
    scope := fun s => proceedingsInterest.Holds s ∨ securityReasons.Holds s
    deontic := .permission fun _ c => c.ruling = true }

/-- RS law čl. 243 st. 3 (quoted above): a transfer to a prison of Republika Srpska. Compliant: no ruling without having asked the minister first. -/
def askFirst : Norm Detainee Act :=
  { source := rsLaw "čl. 243 st. 3"
    scope := fun s => s.toRS = true
    deontic := .duty fun _ c => c.ruling = true → c.asked = true }

/-- A detainee under threat from others is to be moved to a detention unit in Republika Srpska. -/
def witness : Detainee := { toRS := true }

/-- The ruling made without asking. -/
def unasked : Act := { ruling := true, asked := false, consent := false }

theorem unsettled : ¬ Settled courtMayMove askFirst ∧ ¬ Settled askFirst courtMayMove :=
  unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)

/-- The witness in words: a detainee of the Court of BiH is in danger where they are held, and the Court orders their transfer to a detention unit in Republika Srpska without asking the RS minister. Reasons of security require it, so the state law lets the Court make the ruling. It moves a detainee of the
Court of BiH to a prison of Republika Srpska, so the RS law forbids it before the minister's consent has been sought. -/
theorem conflict (h : Determined [securityReasons] witness) : GenuineConflict courtMayMove askFirst :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inr (h _ (by simp))), Norm.applies_of_no_exceptions rfl rfl,
    unasked, rfl, fun hd => Bool.noConfusion (hd rfl)⟩, unsettled⟩

/-! ## Controls -/

/-- Reading 1: the Court must have the consent. -/
def consentFirst : Norm Detainee Act :=
  { askFirst with deontic := .duty fun _ c => c.ruling = true → c.consent = true }

theorem conflict_if_consent_needed (h : Determined [securityReasons] witness) : GenuineConflict courtMayMove consentFirst :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inr (h _ (by simp))), Norm.applies_of_no_exceptions rfl rfl,
    unasked, rfl, fun hd => Bool.noConfusion (hd rfl)⟩, unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- Reading 2: the permission leaves room for the condition of the other law. -/
def courtMayMoveSubjectToOthers : Norm Detainee Act :=
  { courtMayMove with deontic := .permission fun s c => c.ruling = true ∧ (s.toRS = true → c.asked = true) }

theorem no_collision_if_silence_leaves_room (s : Detainee) : ¬ Collide courtMayMoveSubjectToOthers askFirst s := by
  intro ⟨_, hb, _, ha, hn⟩
  exact hn fun _ => ha.2 hb.1

/-- Reading 3: čl. 243 st. 5 takes every detention ordered by the Court of BiH out of st. 3. -/
def askFirstUnlessSt5 : Norm Detainee Act :=
  { askFirst with exceptions := [{ source := rsLaw "čl. 243 st. 5", holds := fun _ => True }] }

theorem no_collision_if_st5_displaces (s : Detainee) : ¬ Collide courtMayMove askFirstUnlessSt5 s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, trivial⟩

/-- Reading 4: the clause of čl. 2 reaches čl. 243 st. 3 and takes in a law of the state. -/
def askFirstYielding : Norm Detainee Act :=
  { askFirst with yields := fun src => src.jurisdiction = .state }

theorem settled_if_clause_of_article_2_reaches : Settled courtMayMove askFirstYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Reading 5: where the person is held elsewhere the RS rule does not apply, so the Court can order detention at once. -/
theorem detention_at_once_meets_both (s : Detainee) (h : s.toRS = false) : ¬ askFirst.applies s :=
  fun ha => Bool.noConfusion (h.symm.trans ha.1)

end BihLaw.Findings.Bih3943
