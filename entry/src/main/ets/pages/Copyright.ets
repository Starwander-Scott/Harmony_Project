// Copyright (c) 2023 Ericple
// OpenBill is licensed under Mulan PSL v2.
// You can use this software according to the terms and conditions of the Mulan PSL v2.
// You may obtain a copy of Mulan PSL v2 at:
// http://license.coscl.org.cn/MulanPSL2
// THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
// See the Mulan PSL v2 for more details.
@Entry
@Component
struct Copyright {
  @Builder
  private buildProfile(name: string, mail: string, avatar: Resource) {
    Column() {
      Image(avatar)
        .width(128)
        .height(128)
        .border({
          width: 2,
          color: "#255BFF",
          radius: 64
        })
      Text(name)
        .fontSize(24)
        .margin(12)
        .fontWeight(FontWeight.Bold)
        .fontColor('black')
      Text("Email: " + mail)
        .fontSize(14)
        .fontColor('black')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 8, bottom: 8 })
  }

  build() {
    Column() {
      this.buildProfile("Li Hao", "lh18860021463@sjtu.edu.cn", $r("app.media.li"))
      this.buildProfile("Chen Yincheng", "cycsjtuer@sjtu.edu.cn", $r("app.media.chen"))
    }
    .padding({ top: 24, bottom: 24, left: 16, right: 16 })
    .justifyContent(FlexAlign.SpaceEvenly)
    .width('100%')
    .height('100%')
    .backgroundColor('white')
  }
}