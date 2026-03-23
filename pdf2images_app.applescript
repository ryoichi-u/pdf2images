-- PDF2Images ドロップレットアプリ
-- PDFをドロップ → デスクトップに original/ と trimmed/ を含むフォルダを作成

on open theFiles
	set desktopPath to POSIX path of (path to desktop folder)
	set successCount to 0
	set failList to {}

	repeat with aFile in theFiles
		set filePath to POSIX path of aFile

		-- PDF ファイルかチェック
		if filePath ends with ".pdf" or filePath ends with ".PDF" then
			-- ファイル名（拡張子なし）を取得
			set baseName to do shell script "basename " & quoted form of filePath & " .pdf | sed 's/.PDF$//'"
			set outDir to desktopPath & baseName

			-- フォルダが既存なら連番付与
			set finalDir to outDir
			set counter to 1
			repeat while (do shell script "test -d " & quoted form of finalDir & " && echo yes || echo no") is "yes"
				set finalDir to outDir & "_" & (counter as text)
				set counter to counter + 1
			end repeat

			-- 変換実行
			try
				set totalPages to do shell script "mdls -raw -name kMDItemNumberOfPages " & quoted form of filePath
				set totalPages to totalPages as integer

				set origDir to finalDir & "/original"
				set trimDir to finalDir & "/trimmed"
				do shell script "mkdir -p " & quoted form of origDir & " " & quoted form of trimDir

				-- ページごとに変換
				repeat with i from 0 to (totalPages - 1)
					set pageNum to i + 1
					set paddedNum to text -3 thru -1 of ("000" & (pageNum as text))
					set origFile to origDir & "/" & baseName & "_p" & paddedNum & ".png"
					set trimFile to trimDir & "/" & baseName & "_p" & paddedNum & ".png"

					-- オリジナル生成
					set convertCmd to "export PATH=/opt/homebrew/bin:$PATH; magick " & quoted form of (filePath & "[" & (i as text) & "]") & " -density 300 " & quoted form of origFile & " 2>&1"
					do shell script convertCmd

					-- トリミング: 上下24pxカット + 横も縦横比維持で中央クロップ
					set trimCmd to "export PATH=/opt/homebrew/bin:$PATH; " & ¬
						"W=$(magick identify -format '%w' " & quoted form of origFile & "); " & ¬
						"H=$(magick identify -format '%h' " & quoted form of origFile & "); " & ¬
						"NEW_H=$((H - 48)); " & ¬
						"RATIO=$(echo \"scale=10; $W / $H\" | bc); " & ¬
						"NEW_W=$(echo \"$RATIO * $NEW_H / 1\" | bc); " & ¬
						"magick " & quoted form of origFile & " -gravity center -crop ${NEW_W}x${NEW_H}+0+0 +repage " & quoted form of trimFile & " 2>&1"
					do shell script trimCmd
				end repeat

				set successCount to successCount + 1

				-- 完了後フォルダを Finder で開く
				do shell script "open " & quoted form of finalDir

			on error errMsg
				set end of failList to baseName & ": " & errMsg
				try
					do shell script "rm -rf " & quoted form of finalDir & " 2>/dev/null || true"
				end try
			end try
		else
			set end of failList to filePath & ": PDFファイルではありません"
		end if
	end repeat

	-- 結果通知
	if (count of failList) is 0 then
		display notification (successCount as text) & "件のPDFを変換しました" with title "PDF2Images" subtitle "デスクトップに出力完了"
	else
		set failMsg to ""
		repeat with f in failList
			set failMsg to failMsg & f & return
		end repeat
		display dialog "一部失敗しました:" & return & return & failMsg with title "PDF2Images" buttons {"OK"} default button "OK" with icon caution
	end if
end open

-- ダブルクリックで起動した場合
on run
	set chosenFiles to choose file with prompt "変換するPDFファイルを選択してください" of type {"com.adobe.pdf"} with multiple selections allowed
	open chosenFiles
end run
