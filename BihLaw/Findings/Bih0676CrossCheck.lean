import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0676, cross-check (MH-1108)

Second formalization, written without reading `BihLaw.Findings.Bih0676` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text of the Закон о здравственој заштити Тузланског
кантона (Službene novine Tuzlanskog kantona 12/25, 2/26) in `corpus/`.

**The texts.**

* čl. 184 st. 1: "У обављању инспекцијских послова из члана 180. овог закона здравствена инспекција, поред
  надлежности утврђених прописом о инспекцијама у Кантону, има право и обавезу забранити рад здравственој установи
  ако: …", item и: "рекламира обављање стручно медицинских поступака и метода здравствене заштите, као и друге
  здравствене услуге које се пружају у здравственој установи, супротно одредбама члана 180. овог закона;". The items
  а to к are alternatives: the rule is item и alone. st. 3: "Одредбе овог члана сходно се примјењују и на приватну
  праксу."
* čl. 180, all four paragraphs: st. 1 the inspection "врши надлежна управа за инспекције"; st. 2 its tasks "обавља
  кантонални здравствени инспектор"; st. 3 divides the institutions between the federal and the cantonal inspector;
  st. 4 the inspector hands a professional lapse or a breach of ethics "на поступање надлежној комори". Each binds
  inspection bodies. None says anything of advertising, or tells an institution to do or not do anything.
* čl. 166 holds the rules on advertising: st. 1 "Забрањено је оглашавање, односно рекламирање здравствених услуга,
  …", st. 2 and 3 what may be announced, st. 4 "сходно се примјењују и на здравствену установу".

**The reading.** Advertising is contrary to the provisions of an article only if the article has a provision
advertising can contravene (`Clan.uredjujeReklamiranje`). st. 4 of čl. 180 is no such provision: an advertisement
against professional ethics is a case for the chamber under it, and what it asks (handing the case over) is asked of
the inspector. The opening reference to čl. 180 ("инспекцијских послова из члана 180.") is right and kept as a
condition of its own. Item к ("из других разлога утврђених законом") may reach forbidden advertising by another
way; that is another ground, not this one.
-/

namespace BihLaw.Findings.Bih0676CrossCheck

open BihLaw

/-- An article advertising could be contrary to. -/
inductive Clan where
  /-- čl. 166 (Оглашавање здравствених услуга) -/
  | cl166
  /-- čl. 180 (Здравствено-инспекцијски надзор) -/
  | cl180
  /-- any other article (taken, conservatively, as one that may regulate advertising) -/
  | drugi
  deriving DecidableEq, Repr

/-- The article has a provision an advertisement can contravene. Only čl. 180 is `false`. -/
def Clan.uredjujeReklamiranje : Clan → Bool
  | .cl180 => false
  | _ => true

/-- Who is inspected. -/
inductive Subjekt where
  /-- "здравствена установа" (st. 1) -/
  | ustanova
  /-- "приватна пракса" (st. 3) -/
  | privatnaPraksa
  /-- anybody else -/
  | ostali
  deriving DecidableEq, Repr

/-- An inspection and the advertising it finds. -/
structure Situation where
  subjekt : Subjekt
  /-- the inspectorate acts "у обављању инспекцијских послова из члана 180." -/
  inspekcijskiPoslovi : Bool
  /-- it advertises procedures, methods or other health services provided in it -/
  reklamira : Bool
  /-- the advertising is contrary to the provisions of this article -/
  suprotno : Clan → Bool
  /-- only the advertising there is can be contrary to an article, and only to one that regulates advertising -/
  osnov : ∀ k, suprotno k = true → reklamira = true ∧ k.uredjujeReklamiranje = true

/-- What the inspectorate does. -/
structure Mjera where
  zabranaRada : Bool

/-- čl. 184 st. 1, item и, with st. 3, the reference pointing to article `k`. Conditions: a health institution (or a
private practice, st. 3), inspected under čl. 180, advertises its services, contrary to the provisions of `k`. Duty
("има право и обавезу"): ban its work. -/
def zabrana (k : Clan) : Norm Situation Mjera :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law
        act := "Закон о здравственој заштити Тузланског кантона"
        gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26"
        article := "čl. 184 st. 1" }
    enacted := 20250821
    scope := fun s => (s.subjekt = .ustanova ∨ s.subjekt = .privatnaPraksa) ∧ s.inspekcijskiPoslovi = true ∧
      s.reklamira = true ∧ s.suprotno k = true
    deontic := .duty fun _ c => c.zabranaRada = true }

/-- The ground as printed. -/
def rule : Norm Situation Mjera := zabrana .cl180

/-- čl. 180 has no provision an advertisement can contravene, so no advertising is "супротно одредбама члана 180."
and item и never applies. -/
theorem defect : DeadRule rule := by
  intro s ⟨_, _, _, h⟩
  exact absurd (s.osnov _ h).2 (by decide)

/-- Control: pointing to čl. 166, the ground is live. -/
theorem repaired_live : ¬ DeadRule (zabrana .cl166) :=
  not_deadRule_of_scope
    (s := { subjekt := .ustanova, inspekcijskiPoslovi := true, reklamira := true
            suprotno := fun k => k == .cl166
            osnov := by intro k h; cases k <;> simp_all [Clan.uredjujeReklamiranje] })
    ⟨Or.inl rfl, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0676CrossCheck
