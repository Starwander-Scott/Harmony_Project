// Copyright (c) 2023 Ericple
// OpenBill is licensed under Mulan PSL v2.
// You can use this software according to the terms and conditions of the Mulan PSL v2.
// You may obtain a copy of Mulan PSL v2 at:
// http://license.coscl.org.cn/MulanPSL2
// THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
// See the Mulan PSL v2 for more details.
import router from '@ohos.router';
import { BillingDirection, BillingInfo, DBManager, Logger } from '@ohos/common';

let TAG = "EconomicChartPage";

interface MonthlyData {
  month: string;
  income: number;
  expense: number;
  balance: number;
}

@Entry
@Component
struct EconomicChartPage {
  @State monthlyData: MonthlyData[] = [];
  @State selectedYear: number = new Date().getFullYear();
  @State maxAmount: number = 0;
  @State totalIncome: number = 0;
  @State totalExpense: number = 0;
  @State netBalance: number = 0;
  @State balanceColor: ResourceColor = '#4CAF50';
  @State activeMetric: number = 0; // 0: 收入, 1: 支出, 2: 净值
  @State topMonths: MonthlyData[] = [];

  onPageShow() {
    this.loadChartData();
  }

  async loadChartData() {
    try {
      const allBillingInfo = await DBManager.getInstance().getAllBillingInfo();
      this.processMonthlyData(allBillingInfo);
    } catch (error) {
      Logger.err(TAG, "Failed to load chart data:", error);
    }
  }

  processMonthlyData(billingInfo: BillingInfo[]) {
    const monthlyDataMap: Map<number, MonthlyData> = new Map();

    // 初始化12个月的数据
    for (let month = 0; month < 12; month++) {
      const monthData: MonthlyData = {
        month: '',
        income: 0,
        expense: 0,
        balance: 0
      };
      monthData.month = (month + 1).toString() + '月';
      monthlyDataMap.set(month, monthData);
    }

    // 处理每个账单记录
    billingInfo.forEach((info: BillingInfo) => {
      const date = new Date(info.timestamp);
      if (date.getFullYear() === this.selectedYear) {
        const month = date.getMonth();
        const currentData = monthlyDataMap.get(month);
        
        if (currentData) {
          if (info.direction === BillingDirection.IN) {
            currentData.income += info.amount;
            currentData.balance += info.amount;
          } else {
            currentData.expense += info.amount;
            currentData.balance -= info.amount;
          }
          monthlyDataMap.set(month, currentData);
        }
      }
    });

    // 转换为数组
    const dataArray: MonthlyData[] = [];
    for (let i = 0; i < 12; i++) {
      const data = monthlyDataMap.get(i);
      if (data) {
        dataArray.push(data);
      }
    }
    this.monthlyData = dataArray;

    this.calculateMaxAmount();
    this.calculateSummary();
    this.updateTopMonths();
  }

  calculateMaxAmount() {
    let max = 0;
    this.monthlyData.forEach((data: MonthlyData) => {
      if (data.income > max) {
        max = data.income;
      }
      if (data.expense > max) {
        max = data.expense;
      }
      if (Math.abs(data.balance) > max) {
        max = Math.abs(data.balance);
      }
    });
    this.maxAmount = max > 0 ? max : 100;
  }

  calculateSummary() {
    let incomeSum = 0;
    let expenseSum = 0;
    let balanceSum = 0;
    
    this.monthlyData.forEach((data: MonthlyData) => {
      incomeSum += data.income;
      expenseSum += data.expense;
      balanceSum += data.balance;
    });
    
    this.totalIncome = incomeSum;
    this.totalExpense = expenseSum;
    this.netBalance = balanceSum;
    this.balanceColor = balanceSum >= 0 ? '#4CAF50' : '#F44336';
    this.updateMaxByMetric();
    this.updateTopMonths();
  }

  getIncomeHeight(data: MonthlyData): string {
    if (this.maxAmount === 0) {
      return '0%';
    }
    const percentage = (data.income / this.maxAmount) * 100;
    return percentage.toString() + '%';
  }

  getExpenseHeight(data: MonthlyData): string {
    if (this.maxAmount === 0) {
      return '0%';
    }
    const percentage = (data.expense / this.maxAmount) * 100;
    return percentage.toString() + '%';
  }

  getMetricValue(data: MonthlyData): number {
    if (this.activeMetric === 0) {
      return data.income;
    }
    if (this.activeMetric === 1) {
      return data.expense;
    }
    return data.balance;
  }

  getMetricHeight(data: MonthlyData): string {
    if (this.maxAmount === 0) {
      return '0%';
    }
    const value = this.getMetricValue(data);
    const percentage = (Math.abs(value) / this.maxAmount) * 100;
    return percentage.toString() + '%';
  }

  getMetricColor(data: MonthlyData): string {
    if (this.activeMetric === 0) {
      return '#4CAF50';
    }
    if (this.activeMetric === 1) {
      return '#F44336';
    }
    return data.balance >= 0 ? '#4CAF50' : '#F44336';
  }

  updateMaxByMetric() {
    let max = 0;
    this.monthlyData.forEach((item: MonthlyData) => {
      const value = this.getMetricValue(item);
      if (Math.abs(value) > max) {
        max = Math.abs(value);
      }
    });
    this.maxAmount = max > 0 ? max : 100;
  }

  switchMetric(metricIndex: number) {
    this.activeMetric = metricIndex;
    this.updateMaxByMetric();
    this.updateTopMonths();
  }

  updateTopMonths() {
    const copy: MonthlyData[] = [];
    for (let i = 0; i < this.monthlyData.length; i++) {
      const src = this.monthlyData[i];
      const item: MonthlyData = {
        month: src.month,
        income: src.income,
        expense: src.expense,
        balance: src.balance
      };
      copy.push(item);
    }
    copy.sort((a: MonthlyData, b: MonthlyData) => {
      const diff = Math.abs(this.getMetricValue(b)) - Math.abs(this.getMetricValue(a));
      return diff;
    });
    const result: MonthlyData[] = [];
    const limit = copy.length > 3 ? 3 : copy.length;
    for (let i = 0; i < limit; i++) {
      result.push(copy[i]);
    }
    this.topMonths = result;
  }

  @Builder
  buildBarChart() {
    Row({ space: 4 }) {
      ForEach(this.monthlyData, (data: MonthlyData, index: number) => {
        Column({ space: 4 }) {
          // 数值提示
          Text(this.getMetricValue(data).toFixed(0))
            .fontSize(10)
            .fontColor(this.getMetricColor(data))
            .width('100%')
            .textAlign(TextAlign.Center)

          // 单柱显示当前指标
          Column() {
            if (this.getMetricValue(data) !== 0) {
              Column()
                .width('100%')
                .height(this.getMetricHeight(data))
                .backgroundColor(this.getMetricColor(data))
                .borderRadius({ topLeft: 4, topRight: 4, bottomLeft: 4, bottomRight: 4 })
            }
          }
          .width('100%')
          .height(140)
          .justifyContent(FlexAlign.End)
          .backgroundColor('#F2F4F7')
          .borderRadius(6)

          // 月份标签（底部）
          Text(data.month)
            .fontSize(11)
            .fontColor($r("app.color.text_gray"))
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .padding({ left: 2, right: 2 })
      }, (item: MonthlyData) => item.month)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 16, bottom: 16 })
  }

  build() {
    Column() {
      // 顶部栏
      Stack() {
        Column() {
          Row() {
            Text("经济图表")
              .fontColor(Color.White)
              .fontSize(24)
              .fontWeight(FontWeight.Medium)
              .textAlign(TextAlign.Center)
              .width('100%')
          }
          .padding({ top: 24, bottom: 16, left: 24, right: 24 })
          .width('100%')

          Row() {
            Button('◀')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor('transparent')
              .width(40)
              .height(36)
              .onClick(() => {
                this.selectedYear--;
                this.loadChartData();
              })

            Text(this.selectedYear.toString() + "年")
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)

            Button('▶')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor('transparent')
              .width(40)
              .height(36)
              .onClick(() => {
                this.selectedYear++;
                this.loadChartData();
              })
          }
          .padding({ left: 16, right: 16, bottom: 16 })
          .width('100%')
        }
        .width('100%')
        .linearGradient({
          angle: 180,
          colors: [
            [$r('app.color.main_theme_blue'), 0],
            ['#FF4F8BFF', 1]
          ],
          repeating: false
        })
      }
      .width('100%')

      // 汇总卡片
      Row({ space: 12 }) {
        Column({ space: 6 }) {
          Text("总收入")
            .fontSize(12)
            .fontColor($r("app.color.text_gray"))
          Text(this.totalIncome.toFixed(2))
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4CAF50')
        }
        .padding(12)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .shadow({ radius: 12, color: $r('app.color.main_theme_shadow') })
        .layoutWeight(1)

        Column({ space: 6 }) {
          Text("总支出")
            .fontSize(12)
            .fontColor($r("app.color.text_gray"))
          Text(this.totalExpense.toFixed(2))
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F44336')
        }
        .padding(12)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .shadow({ radius: 12, color: $r('app.color.main_theme_shadow') })
        .layoutWeight(1)

        Column({ space: 6 }) {
          Text("净余额")
            .fontSize(12)
            .fontColor($r("app.color.text_gray"))
          Text(this.netBalance.toFixed(2))
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.balanceColor)
        }
        .padding(12)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .shadow({ radius: 12, color: $r('app.color.main_theme_shadow') })
        .layoutWeight(1)
      }
      .padding({ left: 16, right: 16, top: 12, bottom: 4 })
      .width('100%')

      // 指标切换
      Row({ space: 8 }) {
        Button('收入')
          .width('30%')
          .height(32)
          .backgroundColor(this.activeMetric === 0 ? '#E8F5E9' : '#FFFFFF')
          .fontColor(this.activeMetric === 0 ? '#2E7D32' : '#4CAF50')
          .borderRadius(16)
          .onClick(() => {
            this.switchMetric(0);
          })

        Button('支出')
          .width('30%')
          .height(32)
          .backgroundColor(this.activeMetric === 1 ? '#FFEBEE' : '#FFFFFF')
          .fontColor(this.activeMetric === 1 ? '#C62828' : '#F44336')
          .borderRadius(16)
          .onClick(() => {
            this.switchMetric(1);
          })

        Button('净值')
          .width('30%')
          .height(32)
          .backgroundColor(this.activeMetric === 2 ? '#E3F2FD' : '#FFFFFF')
          .fontColor(this.activeMetric === 2 ? '#1565C0' : '#1E88E5')
          .borderRadius(16)
          .onClick(() => {
            this.switchMetric(2);
          })
      }
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .width('100%')

      // 图例说明
      Row({ space: 12 }) {
        Row({ space: 4 }) {
          Column()
            .width(12)
            .height(12)
            .backgroundColor('#4CAF50')
          Text("正向")
            .fontSize(12)
        }

        Row({ space: 4 }) {
          Column()
            .width(12)
            .height(12)
            .backgroundColor('#F44336')
          Text("负向")
            .fontSize(12)
        }
      }
      .padding({ left: 16, right: 16, bottom: 8 })
      .justifyContent(FlexAlign.Start)
      .width('100%')

      // 柱状图与滚动区域
      Scroll() {
        Column({ space: 12 }) {
          Column() {
            // Y轴提示
            Row() {
              Text(this.maxAmount.toFixed(0))
                .fontSize(10)
                .fontColor($r("app.color.text_gray"))
              Blank()
            }
            .width('100%')
            .padding({ left: 12, right: 12, bottom: 4 })

            this.buildBarChart()
          }
          .width('100%')

          // Top3 月份卡片
          Column({ space: 6 }) {
            Text("Top 3 波动月份")
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#111827')
              .padding({ left: 4, right: 4 })

            ForEach(this.topMonths, (item: MonthlyData, index: number) => {
              Row() {
                Column() {
                  Text(item.month)
                    .fontSize(13)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#111827')
                  Text("数值: " + this.getMetricValue(item).toFixed(2))
                    .fontSize(12)
                    .fontColor($r("app.color.text_gray"))
                }
                .layoutWeight(1)

                Text(this.getMetricValue(item) >= 0 ? "↑" : "↓")
                  .fontSize(16)
                  .fontColor(this.getMetricColor(item))
              }
              .padding(12)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .shadow({ radius: 10, color: $r('app.color.main_theme_shadow') })
            }, (item: MonthlyData) => item.month)
          }
          .padding({ left: 16, right: 16, bottom: 16 })
        }
      }
      .scrollBar(BarState.Auto)
      .width('100%')
      .layoutWeight(1)

      // 底部按钮
      Button('返回首页')
        .width('90%')
        .height(40)
        .margin({ bottom: 16 })
        .onClick(() => {
          router.back();
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }
}
