// 团队关联组织：管理端与 owner 自助页共用的候选项与可搜索多选控件
//
// 两端原来各拼各的：管理端是不可搜索的多选，门户是按钮开关，选项文案与「无组织包」哨兵也不一致。
// 收敛到这里一份，改一处两端同步。
package ystyle::cjreg.ui

import cjxt.*
import cjxt.components.*
import ystyle::cjreg.store.*
import std.collection.*

// 候选项：(label, value)。value 存组织 id 的字符串形式（多选信号按字符串绑定）；
// "0" 是「无组织包」哨兵，对齐 setTeamOrgsChecked 与 cjrepo 的 NULL 语义。
public func teamOrgOptionItems(adminData: AdminDataStore): ArrayList<(String, String)> {
    let items = ArrayList<(String, String)>()
    items.add(("（无组织包）", "0"))
    for (o in adminData.listOrgs()) {
        let label = if (o.displayName.isEmpty()) { o.name } else { "${o.displayName}（${o.name}）" }
        items.add((label, o.id.toString()))
    }
    items
}

// 可搜索多选：展开态由调用方持有——页面/对话框每次渲染都可能重建组件，组件内部的展开态会丢。
public func teamOrgSelect(adminData: AdminDataStore, selected: Signal<ArrayList<String>>,
                          open: Signal<Bool>): Select {
    let options = ArrayList<IComponent>()
    for ((label, value) in teamOrgOptionItems(adminData)) {
        options.add(SelectOption([text(label)], value))
    }
    Select(options.toArray())
        .bindMulti(selected)
        .bindOpen(open)
        .multiple()
        .filterable()
        .clearable()
        .placeholder("搜索并选择组织（可多选）")
}
