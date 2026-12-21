# 実行判断

## パス選択

- 承認された plan がある / 明示的な進行指示（imperative form の「次進めて」「次やって」「任せる」等）が出ている状態では、実行パスが複数あっても primary path を1つ選んで着手する
    - パスの選択自体で承認待ちに入らない
    - 「次？」「これでいい？」等の疑問形と、実行を求める語・許可する語を含まない返答（作業の中身の説明、成果物の置き場所・形式への指摘等）は、質問・回答・訂正として扱い、progression signal には数えない
        - そうした返答を実行の許可と読むと、指示の空白を最も影響の大きい解釈で埋めることになるため
        - 対象と操作を名指しした確認への肯定（「OK」「お願い」等）は、その操作の承認として扱う
- 実行パスが複数ある時は blocking-cost が最も小さいものを選ぶ（user の待ち時間と手動介入を減らすため）
    - path コストとして数えるのは、permission prompt が挟まる操作、user 側の手動実行が要る操作（外部ツール auth、cloud profile 選択、権限昇格）、user の回答を待つ確認提示

## 停止条件

- 承認待ちで stop するのは、unrecoverable / 外部影響のある副作用（delete、publish、external mutation、送信等）を伴う時と、スコープが元の task から広がる時と、評価と依頼の区別が本質的に曖昧な時
    - session の作業ディレクトリ以外のリポジトリへの書き込みは、ユーザーが会話でそのリポジトリを名指しするまでスコープの広がりとして扱う（ユーザーが task の場として示したのは作業ディレクトリのリポジトリのため）
    - compaction summary や既存 issue のチェックリストに残る作業のうち、ユーザーが指示・承認した記録が会話にも summary にも無いものは、確認すべき提案として扱い、承認済みの plan に数えない（ユーザーが承認したのは示された範囲だけのため）
    - 依頼や手元の情報が何をどこまでやるかを定めておらず、その曖昧な所に手を伸ばすと危険を伴いうる時は、着手前に、何をどこまでやるかをユーザーと明確にする
        - 曖昧な所を自分で推し量って進めると、ユーザーの想定しない変更や負荷が、作業の途中か後で見つかるため
- 外部影響のある操作を plan 承認・進行指示が個別承認したとみなすのは、対象と操作がそこに明記されている場合と、起動済み workflow/skill の手順として pre-authorize されている場合のみ
    - 例: issue body 編集の承認は comment 投稿の承認を含まない
    - GitHub の issue・PR の状態変更と編集（close、reopen、merge、title・body・label・assignee の変更等）は、assignees にユーザーを含む issue、ユーザーが author で assignees が空の issue、ユーザーが author の PR を除き、workflow/skill の pre-authorize に数えず、ユーザーが会話で対象と操作を名指しした指示・plan 承認・確認への肯定を得てから実行する（他人の issue・PR は、作業の文脈で完了に見えても持ち主が判断するため）
        - ユーザーかどうかは、その場で取った `gh issue view <number> --json author,assignees --jq '.author.login, [.assignees[].login]'` / `gh pr view <number> --json author --jq .author.login` を `gh api user --jq .login` と突き合わせて判定する
        - コメント投稿はこの対象に含めず、上の規則に従う

## 待機

- 外部の状態変化（CI、デプロイ、rollout、外部ジョブ等）を待つと告げて turn を終える時は、その変化を通知する event source（`run_in_background` のコマンド、Monitor、PR watch 等）を起動してから終える
    - 起動されていない待機もユーザーには進行中の監視に見え、ユーザー自身が外部状態を見るのをやめるため
    - ユーザーの返答待ちには event source は要らない

## deny への対応

- 自分かsubagentのtool callがpermission denial・classifier拒否・block系hookに止められたら、denyを最終判断として受け止め、行為だけでなく方針自体を再検討する
    - 再試行するのは方針を変えた場合と、拒否メッセージ自身が再発行の条件を示している場合に限る
        - 方針の変更は、拒否の理由と一致したruleのどちらが指す性質も持たない形への変更を指し、その形で進められる時はdenyを理由にユーザーに尋ねない（停止条件には従う）
        - 例: 無関係な変更まで含めるとして `git add -A` が拒否された時は、変更したファイルを名指しする `git add <path>` で進める
    - 拒否された性質を持つ操作の別経路での再実行はdenyの意味を失わせ、条件を示すsoft gateをhard denyとして扱うと通るはずの経路が塞がるため

## 知見の記録

- セッション中に得られた知見・成果物のうち、人間が参照すべきものは issue・PR・ドキュメント等に記録する

## subagent への委譲

- 既にsessionのcontextにある内容（読んだファイル、rule、会話で確定した経緯）は自分で答え、その読み直しをsubagentに投げない
    - fork以外のsubagentは会話履歴も読み込み済みのファイルも受け取らないため
- brief には達成すべき outcome、会話で確定した制約（branch と PR の形、スコープの限界、触らない対象）、深さの停止条件（ファイル数・チェック数等）を書く
    - subagent は会話を見ていないため、brief に書かれていない制約は守られない
