#!/usr/bin/bash
#
# Simplify routine interaction with AWS CloudFormation.
#

set -e # fail the script if any command fails
# set -vx # uncomment to debug the script

usage() {
	echo "${0##*/} <command> </path/to/cf.yaml> [param1=val1 param2=val2 ...]"
	echo "  Commands:"
	awk 'BEGIN { i = 0 }
	/^case "\$cmd"/ { i = 1}
	/^esac/ { i = 0 }
	/^[a-z-]+)$/ {
		if (i) {
			gsub(/)/, "")
			print "    " $0
		}
	}' "$0"
}

cmd="$1"
stack_file="$2"
stack_name=${stack_file%.*}

shift 2 || true

if [ "$cmd" = "" ] || [ "$stack_file" = "" ]; then
	usage
	exit 1
fi

case "$cmd" in
validate)
	aws cloudformation validate-template \
		--template-body file://$stack_file
	;;
create)
	params=""
	if [ "$1" != "" ]; then
		params="--parameters "
		while [ "$1" != "" ]; do
			param_key=$(echo "$1" | cut -f 1 -d =)
			param_val=$(echo "$1" | cut -f 2 -d =)
			params="$params ParameterKey=$param_key,ParameterValue=$param_val"
			shift
		done
	fi

	aws cloudformation create-stack \
		--stack-name $stack_name \
		--template-body file://$stack_file \
		--capabilities CAPABILITY_IAM CAPABILITY_NAMED_IAM \
		$params
	;;
delete)
	aws cloudformation delete-stack \
		--stack-name $stack_name \
		"$@"
		#\
		#--deletion-mode FORCE_DELETE_STACK
	;;
prepare-changes)
	aws cloudformation create-change-set \
		--stack-name $stack_name \
		--change-set-name remove-unwanted-resource \
		--template-body file://$stack_file

	aws cloudformation describe-change-set \
		--stack-name $stack_name \
		--change-set-name remove-unwanted-resource \
		--query "Changes[*].ResourceChange.{Action:Action,LogicalId:LogicalResourceId,Type:ResourceType}"
	;;
apply-changes)
	aws cloudformation execute-change-set \
		--stack-name $stack_name \
		--change-set-name remove-unwanted-resource

	aws cloudformation wait stack-update-complete \
		--stack-name $stack_name
	;;
fetch-output)
	aws cloudformation describe-stacks \
		--stack-name $stack_name \
		--query "Stacks[0].Outputs"
	;;
esac

