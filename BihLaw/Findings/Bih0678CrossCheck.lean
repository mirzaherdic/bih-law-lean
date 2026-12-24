import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0678, cross-check (MH-1108)

Second formalization, written without reading `BihLaw.Findings.Bih0678` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text of the Закон о здравственој заштити Тузланског
кантона (Službene novine Tuzlanskog kantona 12/25, 2/26) in `corpus/`.

**The texts.**

* čl. 159 st. 1: "Здравствени радници који обављају приватну праксу могу привремено обуставити рад изузев
  здравственог радника који има закључен уговор о пружању здравствених услуга са Заводом здравственог осигурања
  Кантона који је дужан обезбиједити замјену."
* st. 2: "Рад се може привремено обуставити због болести, ако је здравствени радник изабран или именован на сталну
  дужност у одређеним органима власти, ако за тај рад прима плату или ако се запосли у конзуларном или дипломатском
  представништву, у случају правомоћне судске одлуке или одузимања лиценце или због другог оправданог разлога."
* st. 4 (the request, within the time limit), st. 5 "Привремена обустава рада може трајати најдуже четири године.",
  st. 6 (the Ministry's rješenje).
* čl. 161 st. 1: "Право на обављање приватне праксе по сили закона престаје ако лице које има одобрење за рад: …
  д) изгуби одобрење за самосталан рад-лиценца; ф) заснује радни однос, …, осим у случају обуставе рада из члана
  159. став (2) овог закона, ако је лице изабрано или именовано на сталну дужност …; …". st. 2: the Ministry issues
  the rješenje on the end of the practice.
* The licence: čl. 43 st. 5 "одобрења за самосталан рад (у даљем тексту: лиценца)"; čl. 135 "Надлежна комора одузима
  здравственом раднику лиценцу, ако: …" (failed renewal, the gravest disciplinary penalty, unlawful extra work).

**The collision.** The chamber revokes the licence of a practitioner with no contract with the insurance institute.
That is "одузимање лиценце" (čl. 159 st. 2), so the practice may be suspended for up to four years: suspended, that
is kept, to be resumed. It is also losing "одобрење за самосталан рад-лиценца" (čl. 161 st. 1 д), so by force of law
the right to the practice has ended, at once and without a choice.

**Why nothing settles it.** One act, so no *lex posterior*; no clause orders the two. *Lex specialis*: each article is
one rule with a list of alternative grounds, and the lists cross (illness is only in čl. 159, death only in čl. 161),
so neither is narrower (`incomparable`). Cut down to the one ground 'revocation', čl. 159 st. 2 would be narrower than
item д, if a licence can also be lost otherwise (it lapses after six years, čl. 134 st. 1). That cut is not made,
because the act itself says where a suspension under čl. 159 st. 2 keeps the right alive against čl. 161: item ф
excepts the suspension of an elected, appointed or consular officer, and item д, two lines above, excepts nothing.
`ground_alone_settled` records what the other view would give, so the reader sees what the finding rests on.

čl. 162 st. 2 ф (the Ministry *may* end the approval of one who "изгуби лиценцу") does not remove the case: it adds a
decision of the Ministry and leaves the end by force of law in čl. 161 as it is.

"другог оправданог разлога" (st. 2) is left to the Ministry; it is a field that is `false` in every situation used
here, so no proof rests on it.
-/

namespace BihLaw.Findings.Bih0678CrossCheck

open BihLaw

/-- How a licence was lost. -/
inductive Gubitak where
  /-- "одузимање лиценце" by the chamber (čl. 135) -/
  | oduzeta
  /-- otherwise: it lapsed after six years without a request to renew it (čl. 134 st. 1) -/
  | istekla
  deriving DecidableEq, Repr

/-- A health worker with an approval for private practice. -/
structure Situation where
  /-- has the approval and runs the practice (čl. 159 st. 1 "обављају приватну праксу", čl. 161 st. 1 "лице које има
  одобрење за рад") -/
  imaPraksu : Bool
  /-- a contract with the canton's insurance institute (čl. 159 st. 1) -/
  ugovorSaZavodom : Bool
  /-- the request was filed within the time limits of čl. 159 st. 4 -/
  zahtjevBlagovremen : Bool
  bolest : Bool
  /-- elected or appointed to a permanent paid office, or employed in a consular or diplomatic mission -/
  funkcija : Bool
  /-- "правомоћна судска одлука" (čl. 159 st. 2), of any content -/
  sudskaOdluka : Bool
  /-- "други оправдани разлог", as determined by the Ministry -/
  drugiRazlog : Bool
  /-- the loss of the licence, if any -/
  licenca : Option Gubitak
  /-- čl. 161 st. 1 а, б, ц: died, or lost working or legal capacity -/
  smrtIliNesposobnost : Bool
  /-- čl. 161 st. 1 ф: entered employment or another independent activity -/
  radniOdnos : Bool
  /-- čl. 161 st. 1 г: lost the premises or the equipment -/
  bezProstora : Bool
  /-- čl. 161 st. 1 х: sentenced to over six months, or a security or protective measure imposed -/
  osuda : Bool
  deriving DecidableEq, Repr

/-- What becomes of the right to the private practice. -/
inductive Ishod where
  /-- the practice is suspended for this many days and the right kept -/
  | obustava (dana : Nat)
  /-- the right has ended -/
  | prestanak
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о здравственој заштити Тузланског кантона"
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

/-- čl. 159 st. 1: "изузев здравственог радника који има закључен уговор … са Заводом". -/
def saZavodom : Exception Situation :=
  { source := src "čl. 159 st. 1", holds := fun s => s.ugovorSaZavodom = true }

/-- čl. 159 st. 1, 2, 4 and 5. Conditions: a private practitioner, a request in time, and one of the grounds of st. 2;
except a practitioner contracted to the insurance institute. Permission: suspend the practice, for at most four
years (4 · 365 days, a day short of any four calendar years with a leap day). -/
def obustava : Norm Situation Ishod :=
  { source := src "čl. 159 st. 2"
    enacted := 20250821
    scope := fun s => s.imaPraksu = true ∧ s.zahtjevBlagovremen = true ∧
      (s.bolest = true ∨ s.funkcija = true ∨ s.sudskaOdluka = true ∨ s.licenca = some .oduzeta ∨
        s.drugiRazlog = true)
    exceptions := [saZavodom]
    deontic := .permission fun _ c => ∃ d, c = .obustava d ∧ d ≤ 4 * 365 }

/-- čl. 161 st. 1. Conditions: a person with an approval who meets one of the items; item ф with its own exception for
the officers of čl. 159 st. 2. Effect by force of law: the right has ended. -/
def prestanak : Norm Situation Ishod :=
  { source := src "čl. 161 st. 1"
    enacted := 20250821
    scope := fun s => s.imaPraksu = true ∧
      (s.smrtIliNesposobnost = true ∨ s.licenca.isSome = true ∨ (s.radniOdnos = true ∧ s.funkcija = false) ∨
        s.bezProstora = true ∨ s.osuda = true)
    deontic := .duty fun _ c => c = .prestanak }

/-- The witness: a private practitioner without a contract with the insurance institute, whose licence the chamber
revoked and who asked for a suspension in time; no other ground of either article. -/
def witness : Situation :=
  { imaPraksu := true, ugovorSaZavodom := false, zahtjevBlagovremen := true, bolest := false, funkcija := false
    sudskaOdluka := false, drugiRazlog := false, licenca := some .oduzeta, smrtIliNesposobnost := false
    radniOdnos := false, bezProstora := false, osuda := false }

/-- An ill practitioner with a valid licence: only čl. 159. -/
def bolestan : Situation := { witness with licenca := none, bolest := true }

/-- A practitioner who died: only čl. 161. -/
def umro : Situation := { witness with licenca := none, smrtIliNesposobnost := true }

theorem collide : Collide obustava prestanak witness := by
  refine ⟨⟨⟨rfl, rfl, .inr (.inr (.inr (.inl rfl)))⟩, ?_⟩, ⟨⟨rfl, .inr (.inl rfl)⟩, ?_⟩,
    .obustava 365, ⟨365, rfl, by decide⟩, ?_⟩
  · intro e he
    simp [obustava] at he
    subst he
    simp [saZavodom, witness]
  · intro e he
    cases he
  · intro h
    cases h

/-- The grounds of the two articles cross. -/
theorem incomparable : ¬ MoreSpecific obustava prestanak ∧ ¬ MoreSpecific prestanak obustava :=
  ⟨not_moreSpecific_of (t := bolestan) ⟨rfl, rfl, .inl rfl⟩ (by simp [prestanak, bolestan, witness]),
    not_moreSpecific_of (t := umro) ⟨rfl, .inl rfl⟩ (by simp [obustava, umro, witness])⟩

/-- The chamber revokes the licence of a practitioner without a contract with the insurance institute: čl. 159 st. 2
lets the practice be suspended and kept for up to four years, čl. 161 st. 1 д ends the right to it by force of law.
No priority rule decides between two provisions of one act whose grounds cross. -/
theorem conflict : GenuineConflict obustava prestanak :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The view not taken: čl. 159 st. 2 cut down to its ground 'revocation of the licence'. -/
def obustavaZbogOduzimanja : Norm Situation Ishod :=
  { obustava with
    scope := fun s => s.imaPraksu = true ∧ s.zahtjevBlagovremen = true ∧ s.licenca = some .oduzeta }

/-- On that view the ground is strictly narrower than čl. 161 and *lex specialis* would settle the pair. The finding
rests on not taking it (module doc: item ф excepts suspensions, item д does not). -/
theorem ground_alone_settled : Settled obustavaZbogOduzimanja prestanak :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => ⟨h.1, .inr (.inl (by rw [h.2.2]; rfl))⟩,
      ⟨umro, ⟨rfl, .inl rfl⟩, by simp [obustavaZbogOduzimanja, umro, witness]⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0678CrossCheck
