import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0683: dismissal of the director when the governing board fails to dismiss within 30 days: by rješenje of the cantonal minister of health for every health institution (TK Zakon o zdravstvenoj zaštiti čl. 65 st. 3) vs by rješenje of the competent minister of health, for an institution the Federation co-founded the federal minister (FBiH Zakon o zdravstvenoj zaštiti čl. 69 st. 3 with čl. 57 st. 2 and čl. 66 st. 3)

Formalized in MH-739. Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26;
12/25 with 2/26 applied in `corpus/`, which does not touch čl. 65; in force 21 August 2025, čl. 223). Zakon o
zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53).

Why both texts govern the case.
* The federal law governs health care in the whole Federation (čl. 1); čl. 69 obliges the governing board of any
  institution to dismiss the director on the eight grounds of st. 2, and st. 3 gives the dismissal to 'nadležni ministar
  zdravstva' when the board does not act within 30 days.
* The cantonal law governs health care in the canton (čl. 1), names among its institutions the university-clinical
  hospital and zavod founded by the canton and the Federation together (čl. 49 st. 2), regulates their boards (čl. 60
  st. 2 and 5–7) and the boards' power to dismiss the director (čl. 61 st. 1 tač. б, 'једног или више кантона и Федерације
  заједно'). Čl. 65 copies federal čl. 69 with the same eight grounds and has no limit by founder; where the federal text
  has 'nadležni ministar zdravstva' it has 'министар здравства кантона'.

The open term. The federal law does not define 'nadležni ministar zdravstva' and čl. 69 does not say who he is by founder,
so it is an `OpenTerm`: `federalCompetent.Holds s` says that the federal minister is the competent minister in `s`. `conflict` takes
it as a hypothesis for the witness. What speaks for it: čl. 57 st. 2 has the federal minister decide by rješenje on the
conditions of institutions of čl. 53 st. 2 and 3 (the jointly founded ones), st. 3 the 'nadležni kantonalni ministar' on
those of cantons, municipalities and private founders, and st. 4 calls the one who so decided 'nadležni ministar zdravstva',
the very words of čl. 69 st. 3; čl. 66 st. 3 has the federal minister consent to the appointment of the director of an
institution 'čiji je osnivač odnosno suosnivač Federacija'. If the term is determined otherwise (the cantonal minister),
nothing collides (`no_collision_cantonal_competent`), as for the canton's own and municipal institutions.

Why no reconciling rule decides. Two legal orders (`unsettled_of_order_ne`); neither article defers to the other's law. No
priority clause of the Constitution is encoded, as in BIH-0460 (the same federal article against Županija Posavska) and
BIH-0463 (a jointly founded hospital).

Modelling choices.
* Situation: the founder, a ground of dismissal (one flag, the grounds being the same), the board's failure to act.
  Conduct: whose rješenje dismisses the director. Each text names one minister, so each is a duty on the conduct.
* Institutions of the Federation alone and private ones are left out of the situation type, for both norms alike.
* No jointly founded institution is known in the canton: the UKC Tuzla's founder is the canton (Zakon o preuzimanju prava
  osnivača nad JZU Klinički centar Tuzla čl. 1), and cantonal čl. 221 st. 3 speaks of a founders' rights takeover still to
  come. The case is legal but not yet actual (severity low).
-/

namespace BihLaw.Findings.Bih0683

open BihLaw

/-- Who founded the health institution (cantonal čl. 49 st. 2–4, federal čl. 53 st. 3–5). -/
inductive Founder where
  | cantonAndFederation
  | canton
  | municipality
  deriving DecidableEq, Repr

/-- A health institution in Tuzlanski kanton and its director. -/
structure Case where
  founder : Founder
  /-- A ground of cantonal čl. 65 st. 2 and federal čl. 69 st. 2 has arisen (the same eight). -/
  ground : Bool
  /-- The board did not dismiss the director within 30 days of learning of it. -/
  boardFailed30Days : Bool
  deriving Repr

/-- The minister whose rješenje dismisses the director. -/
inductive Minister where
  /-- 'министар здравства кантона'. -/
  | cantonal
  | federal
  deriving DecidableEq, Repr

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 69 st. 3" }

/-- Federal čl. 69 st. 3, 'nadležni ministar zdravstva': that he is the federal minister. -/
def federalCompetent : OpenTerm Case :=
  { term := "nadležni ministar zdravstva"
    source := fbihSrc
    decidedBy := "the minister who takes up the dismissal, under review of the court in an administrative dispute (čl. 69 st. 4)"
    why := "the law does not say in čl. 69 which minister is competent for an institution of which founder" }

/-- Cantonal law čl. 65 st. 3: "Ако управни одбор не разријеши директора из разлога прописаних у ставу (2) овог члана у
року од 30 дана од дана сазнања за неки од разлога, рјешење о разрјешењу директора доноси министар здравства кантона."

Conditions encoded: a ground of st. 2; the board has not dismissed within 30 days; any founder. Compliant: the cantonal
minister dismisses. -/
def cantonal : Norm Case Minister :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law,
        act := "Закон о здравственој заштити Тузланског кантона",
        gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article := "čl. 65 st. 3" }
    scope := fun s => s.ground = true ∧ s.boardFailed30Days = true
    deontic := .duty fun _ m => m = .cantonal }

/-- Federal law čl. 69 st. 3: "Ako upravni odbor ne razriješi direktora iz razloga propisanih u stavu 2. ovoga člana u roku
od 30 dana od dana saznanja za neki od razloga, rješenje o razrješenju direktora donosi nadležni ministar zdravstva."

Conditions encoded: a ground of st. 2; the board has not dismissed within 30 days. Compliant: the competent minister
dismisses, the federal one where the term is so determined, otherwise the cantonal one. -/
def federal : Norm Case Minister :=
  { source := fbihSrc
    scope := fun s => s.ground = true ∧ s.boardFailed30Days = true
    deontic := .duty fun s m =>
      (federalCompetent.Holds s → m = .federal) ∧ (¬ federalCompetent.Holds s → m = .cantonal) }

/-- Witness: a university-clinical hospital founded by Tuzlanski kanton and the Federation together. -/
def witness : Case := { founder := .cantonAndFederation, ground := true, boardFailed30Days := true }

/-- The witness in words: the director of a university-clinical hospital founded by Tuzlanski kanton and the Federation
together asks to be relieved, a ground under both laws, and the board does not dismiss him within 30 days. Under cantonal
čl. 65 st. 3 the cantonal minister issues the rješenje on the dismissal. Under federal čl. 69 st. 3 the competent minister of
health does; if that is, for an institution the Federation co-founded, the federal minister, one dismissal would have to be
the rješenje of two ministers. The norms are of two legal orders and neither yields. -/
theorem conflict (h : Determined [federalCompetent] witness) : GenuineConflict cantonal federal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ =>
        Minister.noConfusion (h1.symm.trans (h2.1 (h federalCompetent (List.mem_singleton.mpr rfl))))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: wherever the federal minister is not the competent one (as for the canton's own and municipal institutions),
both laws name the cantonal minister and nothing collides. -/
theorem no_collision_cantonal_competent (s : Case) (h : ¬ federalCompetent.Holds s) :
    ¬ Collide cantonal federal s :=
  fun ⟨_, _, hc⟩ => hc .cantonal ⟨rfl, fun h' => absurd h' h, fun _ => rfl⟩

/-- Control: while the board can still act neither norm governs. -/
theorem no_collision_board_in_time (s : Case) (h : s.boardFailed30Days = false) :
    ¬ Collide cantonal federal s := by
  intro ⟨⟨⟨_, hf⟩, _⟩, _⟩
  rw [h] at hf
  exact Bool.noConfusion hf

end BihLaw.Findings.Bih0683
