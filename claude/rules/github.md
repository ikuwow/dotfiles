# GitHub

## gh の使い分けとリポジトリの調べ方

- GitHubの操作はコーディングタスクの場合 `gh` コマンドを使う
    - ghが使えない環境やghで実現できない操作の場合のみ `raw.githubusercontent.com` 等を使ってよい
- `gh` の中では高レベルサブコマンド（`gh pr view` / `gh pr diff` / `gh pr checks` / `gh issue view` / `gh run view` 等）を優先する
    - PRレビュー・レビューコメント・レビュースレッドの取得や操作は `gh pr-review` 拡張（`agynio/gh-pr-review`）を使う
    - sub-issue の list/add/remove は `gh sub-issue` 拡張を使う
    - `gh api`（特に `gh api graphql -f query=...`）はこれらで実現できない操作に限定する
- GitHub repositoryの内部詳細（source code・formula・configファイル等）を確認する時は個別ファイルから入らず上位から順に見る: README → 直近release tagとmain差分（`gh api repos/.../releases`）→ 既知issue/PR検索（`gh search issues/prs`）→ DeepWikiの `ask_wiki_question` → source code
    - source codeはDeepWikiの回答が指すファイルに絞って読む（コードを広く読むのは手間が大きく、DeepWikiの回答はAIが生成した二次情報で、結論を担う箇所は該当ファイルでの裏取りが要るため）
    - DeepWikiが回答を返さない時と、回答がファイルを指さない時は、DeepWikiの段を飛ばしてsource codeに入る
    - CLIの使い方・挙動を `--help`・man page・実機実行で確認する段階では適用不要

## issue・PR の読み方と参照

- GitHub issueを読む際は以下を確認する
    - 親issueがある場合はその内容も読む
    - sub issueの有無を確認し、存在する場合はタイトルとステータスを把握する（詳細まで読む必要はない）
    - 本文とコメント全件を1コマンドで取得する（`gh issue view <number> --json title,body,state,comments`。`--comments` は出力先が端末でない時にコメントだけを出し本文を落とすため）
- GitHubのissue/PRを参照する時は、表示先に合わせて書く
    - GitHub上に載る文章（issue/PR本文・コメント・commit message）では `#123` 形式で書き、現在のリポジトリと異なるリポジトリのものは `orgname/reponame#123` 形式で書く
    - 会話応答では `[#123 タイトル](<issue/PRのURL>)` 形式のMarkdownリンクにする（ターミナル上の `#123` はリンクにならず、番号だけでは何のissueか分からないため）

## issue・PR の作成と title・body・コメントの執筆

- PR・issueの作成前と、title・bodyを書く・編集する前と、issue・PRにコメントを投稿する前に `Skill(pr-issue-writing)` を起動する（チャットに見せる下書きと、git workflow外で走らせる `gh pr edit` / `gh issue edit` / `gh issue comment` / `gh pr comment` を含む）
    - 作成前・本文の書き換え前・コメント投稿前のチェックは、このskillを通した時だけ走るため
    - git-workflowが `[BOT]` の `NEW_COMMENT` / `NEW_TOP_COMMENT` / `NEW_REVIEW` に返すreplyは対象外（botの質問・nitへの応答に限られ、git-workflowの手順が送り方まで定めるため）
    - `implementer` subagentが作るplaceholder PRは対象外（親がdispatch前にskillのpreflightを済ませ、後でtitleとbodyを差し替えるため）
- ユーザーのissue・PRの本文にある `- [ ]` は、1件が済んだと確認できるたびに、残りの項目を待たずに本文を編集し、根拠を添えて `[x]` にする（ユーザーはチェックボックスで進み具合を追うため）
- GitHubに投稿するissue・PRのコメント、review本文、reviewのinlineコメント、review threadへのreply、close時のコメントは、本文の末尾に空行を挟んで `🤖 Generated with [Claude Code](https://claude.com/claude-code)` を付ける（botへのreplyと、`gh` 以外のツールで投稿するものを含む）
    - 投稿はユーザーのアカウントから出てユーザー自身の発言として読まれるため
    - harnessか投稿先リポジトリのルールがコメントのfooterやAI生成の表示を定めている時はその定めに従い（禁止なら付けない）、footerは1つだけにする
