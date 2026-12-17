// 团队关联组织共享控件：候选项口径（「无组织包」哨兵 + 展示名文案）与可搜索多选渲染。
package ystyle::cjreg.ui

import cjxt.*
import ystyle::cjreg.store.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class TeamOrgSelectTest {
    // 候选项：哨兵 0 恒在首位；有 displayName 的用「显示名（name）」，没有的用 name
    @TestCase
    public func testOptionItemsIncludeNoOrgSentinelAndLabels(): Unit {
        let state = makePortalState("team")
        let withDisplay = state.adminData.createOrg("has-display", "有显示名", 1, 1000)
        let noDisplay = state.adminData.createOrg("no-display", "", 1, 1000)
        let items = teamOrgOptionItems(state.adminData)
        @Expect(items.size, 3)
        @Expect(items[0][0], "（无组织包）")
        @Expect(items[0][1], "0")
        var foundWith = ""
        var foundNo = ""
        for ((label, value) in items) {
            if (value == withDisplay.toString()) { foundWith = label }
            if (value == noDisplay.toString()) { foundNo = label }
        }
        @Expect(foundWith, "有显示名（has-display）")
        @Expect(foundNo, "no-display")
    }

    // 共享 Select：可搜索（is-filterable）+ 多选标签 + 外部展开态（重建组件不丢展开）
    @TestCase
    public func testSelectIsFilterableMultiAndKeepsExternalOpen(): Unit {
        let state = makePortalState("team")
        let oid = state.adminData.createOrg("acme", "示例组织", 1, 1000)
        let selected = Signal<ArrayList<String>>(ArrayList<String>())
        let open = Signal<Bool>(false)
        let sel = teamOrgSelect(state.adminData, selected, open)
        let closed = serializeSubtree(sel.render(), HashMap<String, ActionHandler>())
        @Expect(closed.contains("is-filterable"), true)
        @Expect(closed.contains("搜索并选择组织（可多选）"), true)
        open.set(true)
        let opened = serializeSubtree(sel.render(), HashMap<String, ActionHandler>())
        @Expect(opened.contains("（无组织包）"), true)
        @Expect(opened.contains("示例组织（acme）"), true)
        let picked = ArrayList<String>()
        picked.add(oid.toString())
        selected.set(picked)
        let withTag = serializeSubtree(sel.render(), HashMap<String, ActionHandler>())
        @Expect(withTag.contains("示例组织（acme）"), true)
    }
}
