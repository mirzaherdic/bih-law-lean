import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1301, cross-check (MH-1280)

Second formalization, written without reading `BihLaw.Findings.Bih1301` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1280 and the text in `corpus/`.

**The texts** (Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, 16/08, 7/09, 8/12, 8/13):

* čl. 62 st. 4 (as replaced by 8/13): "Protiv odluke rukovoditelja tijela državne službe za laku povredu službene dužnosti i
  protiv odluke Stegovnog vijeća za tešku povredu službene dužnosti, državni službenik ima pravo podnijeti priziv Povjerenstvu za
  prizive državne službe Županije u roku od 15 dana od dana prijema odluke."
* čl. 74 st. 1: "Odbor za prizive … odlučuje u drugom stupnju o svim prizivima koje se izjave na rješenja rukovoditelja tijela
  državne službe, i o prizivima koji se izjave na odluke stegovnog povjerenstva, kao i prizivima koje se izjave na odluke
  ravnatelja Agencije, i to na zahtjev: a) državnog službenika na kog se sporna odluka … odnosi; …"
* čl. 73 st. 1: "Vlada Županije uspostavlja Odbor državne službe za prizive".
* čl. 84 st. 5: "Do uspostavljanja i početka rada Odbora za prizive, poslove iz nadležnosti Odbora obavljat će Povjerenstvo za
  prizive državne službe Županije." St. 6: it is a "privremeno radno tijelo Vlade Županije".

**Readings.**

* The 'stegovno povjerenstvo' of čl. 74 st. 1 is the body that decides on serious breaches, since 8/13 the Stegovno vijeće
  (čl. 62 st. 3, 62a); 8/13 did not change čl. 74.
* Čl. 74 st. 1 names appeals against disciplinary decisions, and the civil servant as appellant (tač. a), in items of their own.
  It is as special on them as čl. 62 st. 4, so the two are compared on that item, not on the whole list.
* Čl. 84 st. 5 takes the time before the Odbor works out of čl. 74 st. 1: an exception written elsewhere.
* Čl. 62 st. 4 names the Povjerenstvo with no limit in time. One could read the name as standing for the Odbor once that works,
  because the Povjerenstvo is temporary (čl. 84 st. 5 and 6). No provision says so; `no_conflict_if_substituted` shows that the
  conflict goes on that reading.
-/

namespace BihLaw.Findings.Bih1301CrossCheck

open BihLaw

/-- Who may be asked to decide the appeal. -/
inductive Tijelo where
  | povjerenstvoZaPrizive
  | odborZaPrizive
  deriving Repr, DecidableEq

/-- Whose disciplinary decision is appealed, and for which breach (čl. 62 st. 2 and 3). -/
inductive Odluka where
  | rukovoditeljLakaPovreda
  | stegovnoVijeceTeskaPovreda
  deriving Repr, DecidableEq

/-- An appeal of a civil servant against a disciplinary decision about them, lodged within 15 days. -/
structure Priziv where
  odluka : Odluka
  /-- the Odbor za prizive is established and has begun work (čl. 73 st. 1, 84 st. 5) -/
  odborRadi : Bool
  deriving Repr, DecidableEq

def izvor (clanak : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
  gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
  article := clanak

/-- Čl. 62 st. 4, on decisions of the council: "protiv odluke Stegovnog vijeća za tešku povredu službene dužnosti … priziv
Povjerenstvu za prizive državne službe Županije". No condition on the Odbor. -/
def cl62 : Norm Priziv Tijelo where
  source := izvor "čl. 62 st. 4"
  enacted := 20130507
  scope p := p.odluka = .stegovnoVijeceTeskaPovreda
  deontic := .duty fun _ t => t = .povjerenstvoZaPrizive

/-- Čl. 74 st. 1, on decisions of the disciplinary body, at the civil servant's request (tač. a): the Odbor decides.
Exception, čl. 84 st. 5: "Do uspostavljanja i početka rada Odbora za prizive" the Povjerenstvo does its work. -/
def cl74 : Norm Priziv Tijelo where
  source := izvor "čl. 74 st. 1"
  enacted := 20081118
  scope p := p.odluka = .stegovnoVijeceTeskaPovreda
  exceptions := [{ source := izvor "čl. 84 st. 5", holds := fun p => p.odborRadi = false }]
  deontic := .duty fun _ t => t = .odborZaPrizive

/-- An appeal against the council's decision on a serious breach, when the Odbor works. -/
def svjedok : Priziv := ⟨.stegovnoVijeceTeskaPovreda, true⟩

theorem cl74_applies : cl74.applies svjedok := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [cl74, List.mem_singleton] at he
  subst he
  simp [svjedok]

/-- The Odbor za prizive works, and a civil servant dismissed by the Stegovno vijeće for a serious breach appeals in time. Čl. 62
st. 4 sends the appeal to the Povjerenstvo, čl. 74 st. 1 has the Odbor decide it. Both are provisions of one law, on the same
appeals, and no clause says which prevails. -/
theorem conflict : GenuineConflict cl62 cl74 := by
  refine ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl rfl, cl74_applies, ?_⟩, ?_⟩
  · intro t ⟨h1, h2⟩
    have h1' : t = .povjerenstvoZaPrizive := h1
    have h2' : t = .odborZaPrizive := h2
    rw [h1'] at h2'
    cases h2'
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Before the Odbor works there is no collision: čl. 84 st. 5 gives its work to the Povjerenstvo. -/
theorem no_conflict_before (p : Priziv) (h : p.odborRadi = false) : ¬ GenuineConflictAt cl62 cl74 p :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h⟩)

/-- Čl. 62 st. 4 on the reading not taken: the Povjerenstvo is named only as the Odbor's stand-in until it works. -/
def cl62Zamjena : Norm Priziv Tijelo :=
  { cl62 with deontic := .duty fun p t => t = if p.odborRadi then .odborZaPrizive else .povjerenstvoZaPrizive }

/-- On that reading nothing collides. -/
theorem no_conflict_if_substituted : ¬ GenuineConflict cl62Zamjena cl74 := by
  intro ⟨p, ⟨_, h74, hc⟩, _⟩
  have hr : p.odborRadi = true := by
    cases h : p.odborRadi with
    | true => rfl
    | false => exact absurd h (h74.2 _ (List.mem_singleton.2 rfl))
  exact hc .odborZaPrizive ⟨by simp [hr], rfl⟩

end BihLaw.Findings.Bih1301CrossCheck
