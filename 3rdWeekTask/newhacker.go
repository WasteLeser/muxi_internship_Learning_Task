package main

import (
	"fmt"
	"strings"

	"github.com/weiji6/hacker-support/encrypt"
	"github.com/weiji6/hacker-support/httptool"
)

const baseURL = "http://http-theft-bank.gtainccnu.muxixyz.com"

// 取响应头里的第一个值，比如 passport、map-fragments
func headerValue(resp *httptool.HttpResponse, key string) string {
	values, err := resp.GetHeader(key)
	if err != nil || len(values) == 0 {
		return ""
	}
	return values[0]
}

// checkpoint 1：访问 organization/code，从响应头拿到 passport
// httptool 会自动加上 code 请求头（值为当前系统用户名）
func checkpoint1() (passport, fragment string) {
	req, err := httptool.NewRequest(httptool.GETMETHOD, baseURL+"/api/v1/organization/code", "", httptool.DEFAULT)
	if err != nil {
		panic(err)
	}
	resp, err := req.SendRequest()
	if err != nil {
		panic(err)
	}
	resp.ShowBody()
	return headerValue(resp, "passport"), headerValue(resp, "map-fragments")
}

// checkpoint 2：请求 secret_key，把 extra_info 里的 base64 解开，
// 得到 secret_key 和 error_code 两段内容
func checkpoint2(passport string) (secretKey, errorCode, fragment string) {
	req, err := httptool.NewRequest(httptool.GETMETHOD, baseURL+"/api/v1/organization/secret_key", "", httptool.DEFAULT)
	if err != nil {
		panic(err)
	}
	req.AddHeader("passport", passport)
	resp, err := req.SendRequest()
	if err != nil {
		panic(err)
	}
	resp.ShowBody()

	plain, err := encrypt.Base64Decode(resp.Body.Data.ExtraInfo)
	if err != nil {
		panic(err)
	}
	fmt.Println("解码结果:", plain)

	secretKey, errorCode, _ = strings.Cut(plain, ", error_code:")
	secretKey = strings.TrimPrefix(secretKey, "secret_key:")
	return secretKey, errorCode, headerValue(resp, "map-fragments")
}

// checkpoint 3：用 secret_key 加密 error_code，再用 PUT 方法提交到 bank/gate
func checkpoint3(passport, secretKey, errorCode string) (fragment string) {
	encrypted, err := encrypt.AESEncryptOutInBase64([]byte(errorCode), []byte(secretKey))
	if err != nil {
		panic(err)
	}
	req, err := httptool.NewRequest(httptool.PUTMETHOD, baseURL+"/api/v1/bank/gate", string(encrypted), httptool.DEFAULT)
	if err != nil {
		panic(err)
	}
	req.AddHeader("passport", passport)
	resp, err := req.SendRequest()
	if err != nil {
		panic(err)
	}
	resp.ShowBody()
	return headerValue(resp, "map-fragments")
}

// checkpoint 4：先看虹膜门的提示，再下载虹膜样本，最后把样本上传到虹膜门
func checkpoint4(passport string) (fragment string) {
	// 获取场景提示
	req, err := httptool.NewRequest(httptool.GETMETHOD, baseURL+"/api/v1/bank/iris_recognition_gate", "", httptool.DEFAULT)
	if err != nil {
		panic(err)
	}
	req.AddHeader("passport", passport)
	resp, err := req.SendRequest()
	if err != nil {
		panic(err)
	}
	resp.ShowBody()

	// 下载虹膜样本（extra_info 里是 base64 图片，Save 会自动解码存成文件）
	req2, err := httptool.NewRequest(httptool.GETMETHOD, baseURL+"/api/v1/organization/iris_sample", "", httptool.DEFAULT)
	if err != nil {
		panic(err)
	}
	req2.AddHeader("passport", passport)
	resp2, err := req2.SendRequest()
	if err != nil {
		panic(err)
	}
	resp2.ShowBody()
	if err := resp2.Save("iris_sample.jpg"); err != nil {
		panic(err)
	}

	// 上传虹膜样本
	req3, err := httptool.NewRequest(httptool.POSTMETHOD, baseURL+"/api/v1/bank/iris_recognition_gate", "iris_sample.jpg", httptool.FILE)
	if err != nil {
		panic(err)
	}
	req3.AddHeader("passport", passport)
	resp3, err := req3.SendRequest()
	if err != nil {
		panic(err)
	}
	resp3.ShowBody()
	return headerValue(resp3, "map-fragments")
}

// checkpoint 5：把前四个 checkpoint 响应头里的 map-fragments 拼成最后一道门，
// 请求题目文本后，把全排列.cpp 上传到该地址
func checkpoint5(passport string, fragments []string) {
	examURL := baseURL + "/api/v1/" + strings.Join(fragments, "/")
	fmt.Println("最后一道门:", examURL)

	// 获取题目文本
	req, err := httptool.NewRequest(httptool.GETMETHOD, examURL, "", httptool.DEFAULT)
	if err != nil {
		panic(err)
	}
	req.AddHeader("passport", passport)
	resp, err := req.SendRequest()
	if err != nil {
		panic(err)
	}
	resp.ShowBody()

	// 上传全排列程序（当前目录下的 全排列.cpp）
	req2, err := httptool.NewRequest(httptool.POSTMETHOD, examURL, "全排列.cpp", httptool.FILE)
	if err != nil {
		panic(err)
	}
	req2.AddHeader("passport", passport)
	resp2, err := req2.SendRequest()
	if err != nil {
		panic(err)
	}
	resp2.ShowBody()
}

func main() {
	// checkpoint 1：拿 passport
	passport, f1 := checkpoint1()

	// checkpoint 2：拿密钥和错误代码
	secretKey, errorCode, f2 := checkpoint2(passport)

	// checkpoint 3：加密错误代码，突破第一扇门
	f3 := checkpoint3(passport, secretKey, errorCode)

	// checkpoint 4：虹膜识别门
	f4 := checkpoint4(passport)

	// checkpoint 5：拼出最后一道门的路径，上传全排列代码
	fragments := []string{f1, f2, f3, f4}
	fmt.Println("地图碎片:", fragments)
	checkpoint5(passport, fragments)
}
