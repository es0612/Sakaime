import SwiftData

extension ModelContext {
    /// 書き込めなかった変更を残さない。画面と保存先が食い違わないようにするため。
    func saveOrRollback() throws {
        do {
            try save()
        } catch {
            rollback()
            throw error
        }
    }
}
